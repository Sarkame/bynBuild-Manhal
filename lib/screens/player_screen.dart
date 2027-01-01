import 'package:flutter/material.dart';

import '../core/store.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../widgets/common.dart';

/// يفتح المشغّل على درس معيّن (مشغّل تجريبي محلي).
void openPlayer(BuildContext context, Book book, int index) {
  AppStore.instance.play(book, index);
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const PlayerScreen()),
  );
}

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final s = AppStore.instance;
        final book = s.playingBook;
        final lesson = s.currentLesson;

        if (book == null || lesson == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('لا يوجد درس قيد التشغيل')),
          );
        }

        final total = lesson.seconds;
        final pos = s.position.clamp(0, total).toInt();

        return Scaffold(
          backgroundColor: AppColors.navy,
          appBar: AppBar(
            backgroundColor: AppColors.navy,
            title: const Text('يتم التشغيل الآن'),
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              const SizedBox(height: 8),
              Center(child: BookCover(title: book.title, size: 130)),
              const SizedBox(height: 12),
              Text(
                book.title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                lesson.title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.gold, fontSize: 14),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  children: [
                    Slider(
                      value: pos.toDouble(),
                      max: total.toDouble(),
                      activeColor: AppColors.gold,
                      inactiveColor: Colors.white24,
                      onChanged: (v) => s.seek(v.round()),
                    ),
                    Row(
                      children: [
                        Text(fmtTime(pos), style: const TextStyle(color: Colors.white70)),
                        const Spacer(),
                        Text('-${fmtTime(total - pos)}', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: 'تكرار',
                    icon: Icon(
                      s.repeat ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                      color: s.repeat ? AppColors.gold : Colors.white70,
                      size: 28,
                    ),
                    onPressed: s.toggleRepeat,
                  ),
                  IconButton(
                    tooltip: 'السابق',
                    icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 40, matchTextDirection: true),
                    onPressed: s.prev,
                  ),
                  IconButton.filled(
                    tooltip: s.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.navy,
                      fixedSize: const Size(72, 72),
                    ),
                    icon: Icon(s.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 42),
                    onPressed: s.togglePlay,
                  ),
                  IconButton(
                    tooltip: 'التالي',
                    icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 40, matchTextDirection: true),
                    onPressed: s.next,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    const Icon(Icons.volume_down_rounded, color: Colors.white70),
                    Expanded(
                      child: Slider(
                        value: s.volume,
                        activeColor: AppColors.gold,
                        inactiveColor: Colors.white24,
                        onChanged: s.setVolume,
                      ),
                    ),
                    const Icon(Icons.volume_up_rounded, color: Colors.white70),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'مشغّل تجريبي محلي لعرض الواجهة',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: surfaceOf(context),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  children: [
                    const Text('قائمة الدروس', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 6),
                    for (var i = 0; i < book.lessons.length; i++)
                      Builder(
                        builder: (context) {
                          final l = book.lessons[i];
                          final current = i == s.playIndex;
                          return ListTile(
                            selected: current,
                            selectedTileColor: AppColors.gold.withOpacity(.12),
                            leading: Icon(
                              current && s.isPlaying ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
                              color: current ? AppColors.gold : Colors.grey,
                            ),
                            title: Text(
                              l.title,
                              style: TextStyle(fontWeight: current ? FontWeight.bold : FontWeight.normal),
                            ),
                            subtitle: Text(fmtTime(l.seconds)),
                            onTap: () => s.play(book, i),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
