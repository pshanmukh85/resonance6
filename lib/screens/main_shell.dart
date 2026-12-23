import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/player_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/theme_backdrop.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'search_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  void _openTab(int index) => setState(() => _tabIndex = index);

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().current;
    final player = context.watch<PlayerProvider>();

    if (player.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || player.errorMessage == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(player.errorMessage!)),
        );
        player.clearError();
      });
    }

    final screens = [
      HomeScreen(onOpenSearch: () => _openTab(1), onOpenLibrary: () => _openTab(2)),
      const SearchScreen(),
      const LibraryScreen(),
    ];

    return ThemeBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(index: _tabIndex, children: screens),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            Container(
              decoration: BoxDecoration(
                color: theme.bgBase.withValues(alpha: 0.90),
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
              ),
              child: SafeArea(
                top: false,
                child: BottomNavigationBar(
                  currentIndex: _tabIndex,
                  onTap: _openTab,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  selectedItemColor: theme.accent,
                  unselectedItemColor: Colors.white60,
                  type: BottomNavigationBarType.fixed,
                  items: const [
                    BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Discover'),
                    BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Search'),
                    BottomNavigationBarItem(icon: Icon(Icons.library_music_rounded), label: 'Library'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
