import 'package:flutter/material.dart';

import '../core/store.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../widgets/common.dart';
import 'player_screen.dart';

class BookScreen extends StatelessWidget {
  final Book book;
  const BookScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final store = AppStore.instance;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(child: BookCover(title: book.title, size: 140)),
              const SizedBox(height: 16),
              Text(
                book.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                book.description,
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedOf(context)),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InfoChip(
                    icon: Icons.format_list_numbered_rounded,
                    text: '${book.lessons.length} دروس',
                  ),
                  const SizedBox(width: 8),
                  InfoChip(
                    icon: Icons.schedule_rounded,
                    text: fmtTime(book.totalSeconds),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const DemoNote(),
              const SizedBox(height: 16),
              const Text(
                'قائمة الدروس',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < book.lessons.length; i++)
                _LessonTile(
                  book: book,
                  index: i,
                  downloaded: store.downloadFor(book, book.lessons[i]),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final Book book;
  final int index;
  final DownloadItem? downloaded;
  const _LessonTile({required this.book, required this.index, required this.downloaded});

  @override
  Widget build(BuildContext context) {
    final lesson = book.lessons[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      decoration: cardDeco(context),
      child: ListTile(
        onTap: () => openPlayer(context, book, index),
        leading: CircleAvatar(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          child: Text('${index + 1}'),
        ),
        title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(fmtTime(lesson.seconds)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DownloadButton(book: book, lesson: lesson, item: downloaded),
            IconButton(
              tooltip: 'تشغيل',
              icon: const Icon(Icons.play_circle_fill_rounded, color: AppColors.gold, size: 34),
              onPressed: () => openPlayer(context, book, index),
            ),
          ],
        ),
      ),
    );
  }
}

class _DownloadButton extends StatelessWidget {
  final Book book;
  final Lesson lesson;
  final DownloadItem? item;
  const _DownloadButton({required this.book, required this.lesson, required this.item});

  @override
  Widget build(BuildContext context) {
    final d = item;
    if (d == null) {
      return IconButton(
        tooltip: 'تنزيل',
        icon: const Icon(Icons.download_rounded),
        onPressed: () => AppStore.instance.startDownload(book, lesson),
      );
    }
    if (!d.done) {
      return SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              value: d.progress,
              strokeWidth: 2.5,
              color: AppColors.gold,
            ),
          ),
        ),
      );
    }
    return const IconButton(
      tooltip: 'تم التنزيل',
      icon: Icon(Icons.check_circle_rounded, color: AppColors.gold),
      onPressed: null,
    );
  }
}
