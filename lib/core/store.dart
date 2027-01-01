import 'dart:async';

import 'package:flutter/material.dart';

import '../data/catalog.dart';

class DownloadItem {
  final Book book;
  final Lesson lesson;
  double progress = 0;
  Timer? timer;

  DownloadItem(this.book, this.lesson);

  String get key => '${book.id}/${lesson.id}';
  bool get done => progress >= 1;
}

/// حالة التطبيق المحلية (بدون Backend). التنزيل والتشغيل محاكيان للعرض.
class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  // ---------- الإعدادات ----------
  ThemeMode themeMode = ThemeMode.light;
  String quality = 'متوسطة';
  bool autoDownload = false;
  bool wifiOnly = true;
  int rating = 0;
  final List<String> messages = [];

  void setDark(bool value) {
    themeMode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setQuality(String value) {
    quality = value;
    notifyListeners();
  }

  void setAutoDownload(bool value) {
    autoDownload = value;
    notifyListeners();
  }

  void setWifiOnly(bool value) {
    wifiOnly = value;
    notifyListeners();
  }

  void setRating(int value) {
    rating = value;
    notifyListeners();
  }

  void addMessage(String name, String text) {
    messages.add('$name: $text');
    notifyListeners();
  }

  // ---------- التنزيلات (محاكاة محلية) ----------
  final Map<String, DownloadItem> _downloads = {};

  List<DownloadItem> get downloads => _downloads.values.toList().reversed.toList();

  DownloadItem? downloadFor(Book b, Lesson l) => _downloads['${b.id}/${l.id}'];

  void startDownload(Book book, Lesson lesson) {
    final item = DownloadItem(book, lesson);
    if (_downloads.containsKey(item.key)) return;
    _downloads[item.key] = item;
    item.timer = Timer.periodic(const Duration(milliseconds: 150), (t) {
      item.progress = ((item.progress + 0.03).clamp(0.0, 1.0)).toDouble();
      if (item.progress >= 1) {
        t.cancel();
        item.timer = null;
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void deleteDownload(DownloadItem item) {
    item.timer?.cancel();
    _downloads.remove(item.key);
    notifyListeners();
  }

  // ---------- مشغّل الصوت (محاكاة محلية) ----------
  Book? playingBook;
  int playIndex = 0;
  bool isPlaying = false;
  int position = 0;
  bool repeat = false;
  double volume = 0.8;
  Timer? _ticker;

  Lesson? get currentLesson {
    final b = playingBook;
    return b == null ? null : b.lessons[playIndex];
  }

  void play(Book book, int index) {
    final same = playingBook?.id == book.id && playIndex == index;
    playingBook = book;
    playIndex = index;
    if (!same) position = 0;
    isPlaying = true;
    _startTicker();
    notifyListeners();
  }

  void togglePlay() {
    final lesson = currentLesson;
    if (lesson == null) return;
    if (isPlaying) {
      isPlaying = false;
      _ticker?.cancel();
    } else {
      if (position >= lesson.seconds) position = 0;
      isPlaying = true;
      _startTicker();
    }
    notifyListeners();
  }

  void next() {
    final book = playingBook;
    if (book == null) return;
    if (playIndex < book.lessons.length - 1) play(book, playIndex + 1);
  }

  void prev() {
    final book = playingBook;
    if (book == null) return;
    if (position > 3) {
      position = 0;
      notifyListeners();
    } else if (playIndex > 0) {
      play(book, playIndex - 1);
    }
  }

  void seek(int seconds) {
    final lesson = currentLesson;
    if (lesson == null) return;
    position = seconds.clamp(0, lesson.seconds).toInt();
    notifyListeners();
  }

  void toggleRepeat() {
    repeat = !repeat;
    notifyListeners();
  }

  void setVolume(double v) {
    volume = v;
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void _tick(Timer t) {
    final lesson = currentLesson;
    final book = playingBook;
    if (lesson == null || book == null) {
      t.cancel();
      return;
    }
    if (position + 1 < lesson.seconds) {
      position++;
    } else if (repeat) {
      position = 0;
    } else if (playIndex < book.lessons.length - 1) {
      playIndex++;
      position = 0;
    } else {
      position = lesson.seconds;
      isPlaying = false;
      t.cancel();
    }
    notifyListeners();
  }
}
