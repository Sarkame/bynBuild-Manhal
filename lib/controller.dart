import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';
import 'models.dart';

final app = AppController();

class AppController extends ChangeNotifier {
  LibraryData? data;
  bool loading = false;
  String? loadError;
  bool usingCache = false;
  ThemeMode themeMode = ThemeMode.system;
  double speed = 1.0;
  String? playbackError;
  final Map<String, double> downloading = {}; // -1 = غير معروف
  final AudioPlayer player = AudioPlayer();
  Book? playingBook;
  Sheikh? playingSheikh;
  DateTime? sleepEndsAt;

  late SharedPreferences _prefs;
  late Directory _docs;
  final Map<String, int> _positions = {};
  final Set<String> _completed = {};
  final List<StreamSubscription> _subs = [];
  Timer? _sleepTimer;
  String? _curKey;
  int _curPos = 0;
  int _curDur = 0;
  DateTime _lastSave = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _docs = await getApplicationDocumentsDirectory();
    await Directory('${_docs.path}/downloads').create(recursive: true);
    themeMode = ThemeMode.values[_prefs.getInt('theme') ?? 0];
    speed = _prefs.getDouble('speed') ?? 1.0;
    final pos = jsonDecode(_prefs.getString('positions') ?? '{}') as Map<String, dynamic>;
    pos.forEach((k, v) => _positions[k] = (v as num).toInt());
    _completed.addAll(List<String>.from(jsonDecode(_prefs.getString('completed') ?? '[]') as List));
    await player.setSpeed(speed);
    _subs.add(player.currentIndexStream.listen((_) {
      _saveNow();
      notifyListeners();
    }));
    _subs.add(player.playerStateStream.listen((s) {
      if (!s.playing || s.processingState == ProcessingState.completed) _saveNow();
      notifyListeners();
    }));
    _subs.add(player.positionStream.listen(_onPosition));
    loadData();
  }

  // ---------- البيانات ----------

  Future<void> loadData() async {
    if (loading) return;
    loading = true;
    loadError = null;
    notifyListeners();
    final cache = File('${_docs.path}/library_cache.json');
    try {
      final res = await http.get(Uri.parse(kDataUrl)).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw Exception('status ${res.statusCode}');
      final text = utf8.decode(res.bodyBytes);
      final parsed = LibraryData.fromJson(jsonDecode(text) as Map<String, dynamic>);
      await cache.writeAsString(text);
      data = parsed;
      usingCache = false;
    } catch (_) {
      usingCache = true;
      if (data == null && await cache.exists()) {
        try {
          data = LibraryData.fromJson(jsonDecode(await cache.readAsString()) as Map<String, dynamic>);
        } catch (_) {}
      }
      if (data == null) loadError = 'تعذّر تحميل المكتبة. تحقق من الاتصال بالإنترنت ثم أعد المحاولة.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<SearchResult> search(String q) {
    final needle = _norm(q.trim());
    final d = data;
    if (needle.isEmpty || d == null) return [];
    bool m(String s) => _norm(s).contains(needle);
    final out = <SearchResult>[];
    for (final s in d.sheikhs) {
      if (m(s.name)) out.add(SearchResult(sheikh: s));
      for (final b in s.books) {
        if (m(b.title)) out.add(SearchResult(sheikh: s, book: b));
        for (final l in b.lessons) {
          if (m(l.title)) out.add(SearchResult(sheikh: s, book: b, lesson: l));
        }
      }
    }
    return out;
  }

  String _norm(String s) => s
      .replaceAll(RegExp('[\u064B-\u0652]'), '')
      .replaceAll(RegExp('[إأآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .toLowerCase();

  // ---------- التحميل ----------

  String _localPath(Lesson l) => '${_docs.path}/downloads/${l.key}.mp3';

  bool isDownloaded(Lesson l) => File(_localPath(l)).existsSync();

  bool isDone(Lesson l) => _completed.contains(l.key);

  int savedPos(Lesson l) => isDone(l) ? 0 : (_positions[l.key] ?? 0);

  List<DownloadedItem> downloadedItems() {
    final out = <DownloadedItem>[];
    for (final s in data?.sheikhs ?? const <Sheikh>[]) {
      for (final b in s.books) {
        for (final l in b.lessons) {
          if (isDownloaded(l)) out.add(DownloadedItem(s, b, l));
        }
      }
    }
    return out;
  }

  Future<void> downloadLesson(Lesson l) async {
    final k = l.key;
    if (isDownloaded(l) || downloading.containsKey(k)) return;
    downloading[k] = -1;
    notifyListeners();
    final client = http.Client();
    final target = _localPath(l);
    final tmp = File('$target.part');
    try {
      final res = await client.send(http.Request('GET', Uri.parse(l.url))).timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw Exception('status ${res.statusCode}');
      final total = res.contentLength ?? 0;
      var got = 0;
      var lastNotify = 0;
      final sink = tmp.openWrite();
      await for (final chunk in res.stream) {
        sink.add(chunk);
        got += chunk.length;
        if (total > 0) downloading[k] = got / total;
        if (got - lastNotify > 256 * 1024) {
          lastNotify = got;
          notifyListeners();
        }
      }
      await sink.close();
      await tmp.rename(target);
    } catch (_) {
      if (await tmp.exists()) await tmp.delete();
      rethrow;
    } finally {
      client.close();
      downloading.remove(k);
      notifyListeners();
    }
  }

  Future<int> downloadBook(Book b) async {
    var failed = 0;
    for (final l in b.lessons) {
      if (isDownloaded(l)) continue;
      try {
        await downloadLesson(l);
      } catch (_) {
        failed++;
      }
    }
    notifyListeners();
    return failed;
  }

  Future<void> deleteLesson(Lesson l) async {
    final f = File(_localPath(l));
    if (await f.exists()) await f.delete();
    notifyListeners();
  }

  Future<void> deleteBook(Book b) async {
    for (final l in b.lessons) {
      final f = File(_localPath(l));
      if (await f.exists()) await f.delete();
    }
    notifyListeners();
  }

  Future<void> deleteAllDownloads() async {
    final dir = Directory('${_docs.path}/downloads');
    if (await dir.exists()) await dir.delete(recursive: true);
    await dir.create(recursive: true);
    notifyListeners();
  }

  // ---------- التشغيل ----------

  Lesson? get currentLesson {
    final b = playingBook;
    final i = player.currentIndex;
    if (b == null || i == null || i < 0 || i >= b.lessons.length) return null;
    return b.lessons[i];
  }

  Future<void> playLesson(Sheikh s, Book b, int index) async {
    playbackError = null;
    final l = b.lessons[index];
    try {
      if (!identical(playingBook, b)) {
        playingBook = b;
        playingSheikh = s;
        final children = [
          for (final x in b.lessons)
            AudioSource.uri(
              isDownloaded(x) ? Uri.file(_localPath(x)) : Uri.parse(x.url),
              tag: MediaItem(id: x.key, title: x.title, artist: s.name, album: b.title),
            ),
        ];
        await player.setAudioSource(
          ConcatenatingAudioSource(children: children),
          initialIndex: index,
          initialPosition: Duration(milliseconds: savedPos(l)),
        );
      } else if (player.currentIndex != index) {
        await player.seek(Duration(milliseconds: savedPos(l)), index: index);
      }
      await player.play();
    } catch (_) {
      playbackError = 'تعذّر تشغيل الدرس. تحقق من الإنترنت أو حمّل الدرس للاستماع بدون إنترنت.';
    }
    notifyListeners();
  }

  void togglePlay() {
    if (player.playing) {
      player.pause();
    } else {
      player.play();
    }
  }

  Future<void> skip(Duration delta) async {
    final d = player.duration ?? Duration.zero;
    var target = player.position + delta;
    if (target < Duration.zero) target = Duration.zero;
    if (d > Duration.zero && target > d) target = d;
    await player.seek(target);
  }

  Future<void> setSpeed(double s) async {
    speed = s;
    _prefs.setDouble('speed', s);
    await player.setSpeed(s);
    notifyListeners();
  }

  void setTheme(ThemeMode m) {
    themeMode = m;
    _prefs.setInt('theme', m.index);
    notifyListeners();
  }

  void setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    if (minutes == null) {
      sleepEndsAt = null;
    } else {
      sleepEndsAt = DateTime.now().add(Duration(minutes: minutes));
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        player.pause();
        sleepEndsAt = null;
        _sleepTimer = null;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  // ---------- حفظ التقدم ----------

  void _onPosition(Duration pos) {
    final l = currentLesson;
    if (l == null) return;
    _curKey = l.key;
    _curPos = pos.inMilliseconds;
    _curDur = player.duration?.inMilliseconds ?? 0;
    if (_curDur > 0 && _curPos >= _curDur - 3000 && !_completed.contains(l.key)) {
      _completed.add(l.key);
      notifyListeners();
    }
    if (DateTime.now().difference(_lastSave) > const Duration(seconds: 5)) _saveNow();
  }

  void _saveNow() {
    final k = _curKey;
    if (k != null) {
      if (_curDur > 0 && _curPos >= _curDur - 3000) _completed.add(k);
      _positions[k] = _curPos;
    }
    _lastSave = DateTime.now();
    _prefs.setString('positions', jsonEncode(_positions));
    _prefs.setString('completed', jsonEncode(_completed.toList()));
  }
}
