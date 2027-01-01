import 'package:flutter/material.dart';

import '../core/store.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../screens/book_screen.dart';

Color surfaceOf(BuildContext context) => Theme.of(context).colorScheme.surface;

Color mutedOf(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface.withOpacity(.65);

BoxDecoration cardDeco(BuildContext context) => BoxDecoration(
      color: surfaceOf(context),
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4)),
      ],
    );

/// غلاف رمزي أنيق للكتاب (بدون صور خارجية).
class BookCover extends StatelessWidget {
  final String title;
  final double size;
  const BookCover({super.key, required this.title, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 1.25,
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.navy, Color(0xFF1E3A70)],
        ),
        borderRadius: BorderRadius.circular(size * 0.14),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, color: AppColors.gold, size: size * 0.32),
          SizedBox(height: size * 0.08),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.11,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة كتاب في القوائم.
class BookTile extends StatelessWidget {
  final Book book;
  const BookTile({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surfaceOf(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => BookScreen(book: book)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              BookCover(title: book.title, size: 60),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: mutedOf(context)),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.format_list_numbered_rounded, size: 15, color: AppColors.gold),
                        const SizedBox(width: 4),
                        Text('${book.lessons.length} دروس', style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 12),
                        const Icon(Icons.schedule_rounded, size: 15, color: AppColors.gold),
                        const SizedBox(width: 4),
                        Text(fmtTime(book.totalSeconds), style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_back_ios_new_rounded, size: 16, matchTextDirection: true),
            ],
          ),
        ),
      ),
    );
  }
}

class InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const InfoChip({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.gold.withOpacity(.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.gold),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class DemoNote extends StatelessWidget {
  const DemoNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gold.withOpacity(.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withOpacity(.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.gold),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'هذه بيانات عرض تجريبية، وليست تسجيلات حقيقية.',
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.gold),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: mutedOf(context))),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isDark ? AppColors.gold : AppColors.navy,
        ),
      ),
    );
  }
}

class CardBlock extends StatelessWidget {
  final List<Widget> children;
  const CardBlock({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: cardDeco(context),
      child: Column(children: children),
    );
  }
}

Future<void> showRatingDialog(BuildContext context) async {
  int selected = AppStore.instance.rating;
  final result = await showDialog<int>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: const Text('قيّم منهل'),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            5,
            (i) => IconButton(
              icon: Icon(
                i < selected ? Icons.star_rounded : Icons.star_outline_rounded,
                color: AppColors.gold,
              ),
              onPressed: () => setS(() => selected = i + 1),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: selected == 0 ? null : () => Navigator.pop(ctx, selected),
            child: const Text('إرسال'),
          ),
        ],
      ),
    ),
  );
  if (result != null) {
    AppStore.instance.setRating(result);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('شكراً لتقييمك ($result/5)')),
      );
    }
  }
}
