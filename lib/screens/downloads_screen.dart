import 'package:flutter/material.dart';

import '../core/store.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../widgets/common.dart';
import 'player_screen.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تنزيلاتي')),
      body: ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final items = AppStore.instance.downloads;
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.download_for_offline_outlined,
              title: 'لا توجد تنزيلات بعد',
              subtitle: 'حمّل الدروس من صفحة الكتاب لتظهر هنا.',
            );
          }
          final ready = items.where((e) => e.done).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: cardDeco(context),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${ready.length} درس جاهز في الجهاز',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: ready.isEmpty
                          ? null
                          : () {
                              final first = ready.first;
                              openPlayer(
                                context,
                                first.book,
                                first.book.lessons.indexOf(first.lesson),
                              );
                            },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('تشغيل'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _DownloadTile(item: item),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DownloadTile extends StatelessWidget {
  final DownloadItem item;
  const _DownloadTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final lesson = item.lesson;
    final book = item.book;
    final pct = (item.progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDeco(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded, color: AppColors.gold),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      lesson.title,
                      style: TextStyle(color: mutedOf(context), fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'حذف التنزيل',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () {
                  AppStore.instance.deleteDownload(item);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم حذف التنزيل')),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (!item.done) ...[
            LinearProgressIndicator(
              value: item.progress,
              color: AppColors.gold,
              backgroundColor: AppColors.gold.withOpacity(.2),
            ),
            const SizedBox(height: 6),
          ],
          Row(
            children: [
              Text(
                fmtSize(lesson.seconds),
                style: TextStyle(fontSize: 12, color: mutedOf(context)),
              ),
              const SizedBox(width: 12),
              Text(
                item.done ? 'تم التنزيل' : 'جاري التنزيل $pct%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: item.done ? AppColors.gold : mutedOf(context),
                ),
              ),
              const Spacer(),
              if (item.done)
                TextButton.icon(
                  onPressed: () => openPlayer(context, book, book.lessons.indexOf(lesson)),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('تشغيل'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
