import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'controller.dart';
import 'ui_library.dart';
import 'ui_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    Permission.notification.request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [LibraryTab(), SearchTab(), DownloadsTab()],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.library_music_outlined), selectedIcon: Icon(Icons.library_music), label: 'المكتبة'),
              NavigationDestination(icon: Icon(Icons.search), label: 'بحث'),
              NavigationDestination(icon: Icon(Icons.download_done_outlined), selectedIcon: Icon(Icons.download_done), label: 'التحميلات'),
            ],
          ),
        ],
      ),
    );
  }
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final l = app.currentLesson;
        final b = app.playingBook;
        if (b == null || l == null) return const SizedBox.shrink();
        final cs = Theme.of(context).colorScheme;
        return Material(
          color: cs.secondaryContainer,
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerScreen())),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(b.author.isEmpty ? b.title : '${b.author} • ${b.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  StreamBuilder<bool>(
                    stream: app.player.playingStream,
                    initialData: app.player.playing,
                    builder: (context, snap) => IconButton(
                      iconSize: 40,
                      onPressed: app.togglePlay,
                      icon: Icon(snap.data == true ? Icons.pause_circle_filled : Icons.play_circle_filled),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
