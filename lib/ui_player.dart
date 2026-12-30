import 'package:flutter/material.dart';

import 'controller.dart';
import 'models.dart';

String fmt(Duration d) {
  if (d.isNegative) d = Duration.zero;
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

Future<void> playAndOpen(BuildContext context, Sheikh s, Book b, int index) async {
  await app.playLesson(s, b, index);
  if (!context.mounted) return;
  if (app.playbackError != null) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(app.playbackError!)));
    return;
  }
  Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerScreen()));
}

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final player = app.player;
    return Scaffold(
      appBar: AppBar(title: const Text('المشغّل')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final l = app.currentLesson;
          final b = app.playingBook;
          if (l == null || b == null) return const Center(child: Text('لا يوجد درس قيد التشغيل'));
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(32)),
                  child: Icon(Icons.menu_book_rounded, size: 88, color: cs.onPrimaryContainer),
                ),
                const SizedBox(height: 20),
                Text(l.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('${app.playingSheikh?.name ?? ''}\n${b.title}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 20),
                if (app.playbackError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(app.playbackError!, textAlign: TextAlign.center, style: TextStyle(color: cs.error)),
                  ),
                StreamBuilder<Duration>(
                  stream: player.positionStream,
                  builder: (context, posSnap) => StreamBuilder<Duration?>(
                    stream: player.durationStream,
                    builder: (context, durSnap) {
                      final dur = durSnap.data ?? Duration.zero;
                      final pos = posSnap.data ?? Duration.zero;
                      final maxMs = dur.inMilliseconds.toDouble();
                      final raw = _drag ?? pos.inMilliseconds.toDouble();
                      final curMs = maxMs > 0 ? raw.clamp(0.0, maxMs).toDouble() : 0.0;
                      return Column(
                        children: [
                          Slider(
                            value: curMs,
                            max: maxMs > 0 ? maxMs : 1,
                            onChanged: maxMs > 0 ? (v) => setState(() => _drag = v) : null,
                            onChangeEnd: maxMs > 0
                                ? (v) {
                                    setState(() => _drag = null);
                                    player.seek(Duration(milliseconds: v.round()));
                                  }
                                : null,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(fmt(Duration(milliseconds: curMs.round()))),
                                Text(fmt(dur)),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      iconSize: 36,
                      tooltip: 'الدرس السابق',
                      icon: const Icon(Icons.skip_previous_rounded),
                      onPressed: () => player.seekToPrevious(),
                    ),
                    _SkipButton(forward: false, onTap: () => app.skip(const Duration(seconds: -15))),
                    StreamBuilder<bool>(
                      stream: player.playingStream,
                      initialData: player.playing,
                      builder: (context, s) => FilledButton(
                        onPressed: app.togglePlay,
                        style: FilledButton.styleFrom(shape: const CircleBorder(), padding: const EdgeInsets.all(18)),
                        child: Icon(s.data == true ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 40),
                      ),
                    ),
                    _SkipButton(forward: true, onTap: () => app.skip(const Duration(seconds: 15))),
                    IconButton(
                      iconSize: 36,
                      tooltip: 'الدرس التالي',
                      icon: const Icon(Icons.skip_next_rounded),
                      onPressed: () => player.seekToNext(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('سرعة التشغيل'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final s in const [1.0, 1.25, 1.5, 2.0])
                      ChoiceChip(
                        label: Text('${s.toString().replaceAll('.0', '')}x'),
                        selected: app.speed == s,
                        onSelected: (_) => app.setSpeed(s),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                StreamBuilder<int>(
                  stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
                  builder: (context, _) {
                    final end = app.sleepEndsAt;
                    return OutlinedButton.icon(
                      onPressed: () => _sleepSheet(context),
                      icon: const Icon(Icons.bedtime_outlined),
                      label: Text(end == null ? 'مؤقت النوم' : 'ينتهي المؤقت خلال ${fmt(end.difference(DateTime.now()))}'),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _sleepSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('مؤقت النوم', style: TextStyle(fontWeight: FontWeight.bold))),
            ListTile(
              leading: const Icon(Icons.timer_off_outlined),
              title: const Text('إيقاف المؤقت'),
              onTap: () {
                app.setSleepTimer(null);
                Navigator.pop(ctx);
              },
            ),
            for (final m in const [5, 10, 15, 30, 45, 60])
              ListTile(
                title: Text('$m دقيقة'),
                onTap: () {
                  app.setSleepTimer(m);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.forward, required this.onTap});

  final bool forward;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      iconSize: 40,
      tooltip: forward ? 'تقديم 15 ثانية' : 'تأخير 15 ثانية',
      onPressed: onTap,
      icon: Stack(
        alignment: Alignment.center,
        children: [
          Icon(forward ? Icons.rotate_right : Icons.rotate_left, size: 40),
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Text('15', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
