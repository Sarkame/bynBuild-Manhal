import 'package:flutter/material.dart';

import 'controller.dart';
import 'models.dart';
import 'ui_player.dart';

IconData categoryIcon(String name) {
  switch (name) {
    case 'العقيدة':
      return Icons.auto_stories_outlined;
    case 'الفقه':
      return Icons.balance;
    case 'الحديث':
      return Icons.format_quote;
    case 'التاريخ':
      return Icons.history_edu;
    case 'التفسير':
      return Icons.menu_book_outlined;
    case 'المحاضرات':
      return Icons.record_voice_over_outlined;
    default:
      return Icons.library_books_outlined;
  }
}

class LibraryTab extends StatelessWidget {
  const LibraryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/logo.png', height: 32),
            const SizedBox(width: 8),
            const Text('المنهل'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'تحديث المكتبة',
            icon: const Icon(Icons.refresh),
            onPressed: () => app.loadData(),
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: 'المظهر',
            icon: const Icon(Icons.brightness_6_outlined),
            onSelected: app.setTheme,
            itemBuilder: (_) => const [
              PopupMenuItem(value: ThemeMode.system, child: Text('تلقائي حسب الجهاز')),
              PopupMenuItem(value: ThemeMode.light, child: Text('فاتح')),
              PopupMenuItem(value: ThemeMode.dark, child: Text('داكن')),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final d = app.data;
          if (d == null) {
            if (app.loading) return const Center(child: CircularProgressIndicator());
            return _ErrorView(message: app.loadError ?? 'لا توجد بيانات', onRetry: () => app.loadData());
          }
          return Column(
            children: [
              if (app.loading) const LinearProgressIndicator(),
              if (app.usingCache) const _Banner(text: 'تعذّر التحديث، تُعرض آخر نسخة محفوظة على الجهاز'),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: d.categories.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: Image.asset('assets/logo.png', height: 120)),
                      );
                    }
                    return _CategoryCard(category: d.categories[i - 1]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final n = category.books.length;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: cs.primaryContainer,
          child: Icon(categoryIcon(category.name), color: cs.onPrimaryContainer),
        ),
        title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17)),
        subtitle: Text(n == 0 ? 'قريباً' : '$n كتاب'),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryScreen(category: category))),
      ),
    );
  }
}

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key, required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: category.books.isEmpty
          ? const Center(child: Text('لا توجد كتب في هذا القسم بعد'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: category.books.length,
              itemBuilder: (context, i) => ListenableBuilder(
                listenable: app,
                builder: (context, _) => _BookCard(book: category.books[i]),
              ),
            ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final total = book.lessons.length;
    final downloaded = book.lessons.where(app.isDownloaded).length;
    final done = book.lessons.where(app.isDone).length;
    final all = total > 0 && downloaded == total;
    final author = book.author.isEmpty ? '' : '${book.author}\n';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(book.title),
        subtitle: Text('$author$total درس • مكتمل $done • محمّل $downloaded'),
        isThreeLine: book.author.isNotEmpty,
        trailing: all
            ? const Icon(Icons.download_done, color: Colors.green)
            : IconButton(
                tooltip: 'تحميل الكتاب كاملاً',
                icon: const Icon(Icons.download_outlined),
                onPressed: () => downloadBookWithFeedback(context, book),
              ),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookScreen(book: book))),
      ),
    );
  }
}

Future<void> downloadBookWithFeedback(BuildContext context, Book b) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(const SnackBar(content: Text('جارٍ تحميل الكتاب...'), duration: Duration(minutes: 10)));
  final failed = await app.downloadBook(b);
  messenger.hideCurrentSnackBar();
  final ok = b.lessons.length - failed;
  messenger.showSnackBar(
    SnackBar(
      content: Text(failed == 0
          ? 'تم تحميل الكتاب كاملاً'
          : 'تم تحميل $ok درس، وتعذّر تحميل $failed. تحقق من الإنترنت ثم أعد المحاولة.'),
    ),
  );
}

class BookScreen extends StatelessWidget {
  const BookScreen({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'dl') {
                await downloadBookWithFeedback(context, book);
              } else if (v == 'del') {
                await app.deleteBook(book);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'dl', child: Text('تحميل الكتاب كاملاً')),
              PopupMenuItem(value: 'del', child: Text('حذف تحميلات الكتاب')),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: book.lessons.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) return _Header(book: book);
            return _LessonTile(book: book, index: i - 1);
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final firstUndone = book.lessons.indexWhere((l) => !app.isDone(l));
    final startIdx = firstUndone < 0 ? 0 : firstUndone;
    final started = book.lessons.any((l) => app.isDone(l) || app.savedPos(l) > 0);
    final empty = book.lessons.isEmpty;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            if (book.author.isNotEmpty) Text(book.author),
            const SizedBox(height: 4),
            Text('${book.lessons.length} درس', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: empty ? null : () => playAndOpen(context, book, startIdx),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(started ? 'متابعة الاستماع' : 'تشغيل الكتاب كاملاً'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: empty ? null : () => downloadBookWithFeedback(context, book),
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('تحميل'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({required this.book, required this.index});

  final Book book;
  final int index;

  Future<void> _download(BuildContext context, Lesson l) async {
    try {
      await app.downloadLesson(l);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّر تحميل الدرس. تحقق من الإنترنت.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = book.lessons[index];
    final cs = Theme.of(context).colorScheme;
    final done = app.isDone(l);
    final downloaded = app.isDownloaded(l);
    final progress = app.downloading[l.key];
    final pos = app.savedPos(l);
    final String? sub = done
        ? 'مكتمل'
        : pos > 0
            ? 'متوقف عند ${fmt(Duration(milliseconds: pos))}'
            : downloaded
                ? 'محمّل للاستماع بدون إنترنت'
                : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => playAndOpen(context, book, index),
        leading: CircleAvatar(
          backgroundColor: done ? Colors.green : cs.secondaryContainer,
          child: done ? const Icon(Icons.check, color: Colors.white) : Text('${index + 1}'),
        ),
        title: Text(l.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: sub == null ? null : Text(sub),
        trailing: progress != null
            ? Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5, value: progress < 0 ? null : progress),
                ),
              )
            : downloaded
                ? IconButton(
                    tooltip: 'حذف الملف المحمّل',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => app.deleteLesson(l),
                  )
                : IconButton(
                    tooltip: 'تحميل الدرس',
                    icon: const Icon(Icons.download_outlined),
                    onPressed: () => _download(context, l),
                  ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 64),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة')),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('البحث')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(
                hintText: 'ابحث عن قسم أو كتاب أو درس',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: app,
              builder: (context, _) {
                if (app.data == null) return const Center(child: Text('لم تُحمَّل المكتبة بعد'));
                if (_q.trim().isEmpty) return const Center(child: Text('اكتب للبحث في المكتبة'));
                final results = app.search(_q);
                if (results.isEmpty) return const Center(child: Text('لا توجد نتائج'));
                return ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, i) => _resultTile(context, results[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultTile(BuildContext context, SearchResult r) {
    if (r.lesson != null) {
      return ListTile(
        leading: const Icon(Icons.audiotrack_outlined),
        title: Text(r.lesson!.title),
        subtitle: Text('${r.book!.title} • ${r.category.name}'),
        onTap: () => _open(context, r),
      );
    }
    if (r.book != null) {
      return ListTile(
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(r.book!.title),
        subtitle: Text(r.book!.author.isEmpty ? r.category.name : '${r.book!.author} • ${r.category.name}'),
        onTap: () => _open(context, r),
      );
    }
    return ListTile(
      leading: Icon(categoryIcon(r.category.name)),
      title: Text(r.category.name),
      subtitle: const Text('قسم'),
      onTap: () => _open(context, r),
    );
  }

  void _open(BuildContext context, SearchResult r) {
    final page = r.book != null
        ? BookScreen(book: r.book!)
        : CategoryScreen(category: r.category);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}

class DownloadsTab extends StatelessWidget {
  const DownloadsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التحميلات'),
        actions: [
          IconButton(
            tooltip: 'حذف كل التحميلات',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => _confirmDeleteAll(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final items = app.downloadedItems();
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.download_for_offline_outlined, size: 64),
                    SizedBox(height: 12),
                    Text('لا توجد دروس محمّلة بعد.\nحمّل الدروس لتستمع إليها بدون إنترنت.', textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final it = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.audiotrack_outlined),
                  title: Text(it.lesson.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${it.book.title}${it.book.author.isEmpty ? '' : ' • ${it.book.author}'}', maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    tooltip: 'حذف',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => app.deleteLesson(it.lesson),
                  ),
                  onTap: () => playAndOpen(context, it.book, it.book.lessons.indexOf(it.lesson)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف كل التحميلات؟'),
        content: const Text('سيتم حذف الملفات المحمّلة من الجهاز، ويمكنك تحميلها من جديد.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف')),
        ],
      ),
    );
    if (ok == true) await app.deleteAllDownloads();
  }
}
