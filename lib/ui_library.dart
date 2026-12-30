import 'package:flutter/material.dart';

import 'controller.dart';
import 'models.dart';
import 'ui_player.dart';

class LibraryTab extends StatelessWidget {
  const LibraryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المنهل'),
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
                child: d.sheikhs.isEmpty
                    ? const Center(child: Text('المكتبة فارغة'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: d.sheikhs.length,
                        itemBuilder: (context, i) => _SheikhCard(sheikh: d.sheikhs[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SheikhCard extends StatelessWidget {
  const _SheikhCard({required this.sheikh});

  final Sheikh sheikh;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: cs.primaryContainer,
          child: Text(
            sheikh.name.isEmpty ? '?' : sheikh.name.substring(0, 1),
            style: TextStyle(color: cs.onPrimaryContainer, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(sheikh.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${sheikh.books.length} كتاب'),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SheikhScreen(sheikh: sheikh))),
      ),
    );
  }
}

class SheikhScreen extends StatelessWidget {
  const SheikhScreen({super.key, required this.sheikh});

  final Sheikh sheikh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(sheikh.name)),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: sheikh.books.length,
          itemBuilder: (context, i) => _BookCard(sheikh: sheikh, book: sheikh.books[i]),
        ),
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.sheikh, required this.book});

  final Sheikh sheikh;
  final Book book;

  @override
  Widget build(BuildContext context) {
    final total = book.lessons.length;
    final downloaded = book.lessons.where(app.isDownloaded).length;
    final done = book.lessons.where(app.isDone).length;
    final all = total > 0 && downloaded == total;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(book.title),
        subtitle: Text('$total درس • مكتمل $done • محمّل $downloaded'),
        trailing: all
            ? const Icon(Icons.download_done, color: Colors.green)
            : IconButton(
                tooltip: 'تحميل الكتاب كاملاً',
                icon: const Icon(Icons.download_outlined),
                onPressed: () => downloadBookWithFeedback(context, book),
              ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BookScreen(sheikh: sheikh, book: book)),
        ),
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
  const BookScreen({super.key, required this.sheikh, required this.book});

  final Sheikh sheikh;
  final Book book;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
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
          itemCount: book.lessons.length,
          itemBuilder: (context, i) => _LessonTile(sheikh: sheikh, book: book, index: i),
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({required this.sheikh, required this.book, required this.index});

  final Sheikh sheikh;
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
        onTap: () => playAndOpen(context, sheikh, book, index),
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
                hintText: 'ابحث عن شيخ أو كتاب أو درس',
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
        subtitle: Text('${r.book!.title} • ${r.sheikh.name}'),
        onTap: () => _open(context, r),
      );
    }
    if (r.book != null) {
      return ListTile(
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(r.book!.title),
        subtitle: Text(r.sheikh.name),
        onTap: () => _open(context, r),
      );
    }
    return ListTile(
      leading: const Icon(Icons.person_outline),
      title: Text(r.sheikh.name),
      subtitle: const Text('شيخ'),
      onTap: () => _open(context, r),
    );
  }

  void _open(BuildContext context, SearchResult r) {
    final page = r.book != null
        ? BookScreen(sheikh: r.sheikh, book: r.book!)
        : SheikhScreen(sheikh: r.sheikh);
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
                  subtitle: Text('${it.book.title} • ${it.sheikh.name}', maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    tooltip: 'حذف',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => app.deleteLesson(it.lesson),
                  ),
                  onTap: () => playAndOpen(context, it.sheikh, it.book, it.book.lessons.indexOf(it.lesson)),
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
