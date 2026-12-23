import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/theme_provider.dart';
import '../services/music_service.dart';
import '../widgets/track_options_sheet.dart';
import '../widgets/track_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<Track> _results = [];
  bool _loading = false;
  String? _error;

  static const _quickMoods = [
    'Arijit Singh',
    'The Weeknd',
    'Hans Zimmer',
    'Metro Boomin',
    'Lofi Chill',
    'Valorant OST',
    'AR Rahman',
    'Electronic',
  ];

  void _onQueryChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      setState(() {
        _results = [];
        _error = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 420), () => _runSearch(value));
  }

  Future<void> _runSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final music = context.read<MusicService>();
      final tracks = await music.search(trimmed);
      if (!mounted) return;
      await context.read<LibraryProvider>().addSearchHistory(trimmed);
      setState(() {
        _results = tracks;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Search unavailable right now. Check your internet connection.';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().current;
    final lib = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final query = _controller.text.trim().toLowerCase();

    final suggestions = query.isEmpty
        ? lib.searchHistory
        : [
            ...lib.searchHistory.where((h) => h.toLowerCase().contains(query)),
            ..._quickMoods.where((m) => m.toLowerCase().contains(query)),
          ].toSet().take(5).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: const Text(
              'Search',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),

          // Custom theme-styled search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: theme.bgSurface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(theme.id == 'valorant' ? 6 : 16),
                border: Border.all(color: theme.borderGlow, width: 1.4),
                boxShadow: [
                  BoxShadow(
                    color: theme.accent.withValues(alpha: 0.16),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: theme.accent, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: _onQueryChanged,
                      onSubmitted: _runSearch,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: theme.searchPlaceholder,
                        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (_controller.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white60, size: 18),
                      onPressed: () {
                        _controller.clear();
                        _onQueryChanged('');
                      },
                    ),
                  ElevatedButton(
                    onPressed: () => _runSearch(_controller.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.accent,
                      foregroundColor: theme.accentFg,
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(theme.id == 'valorant' ? 4 : 10),
                      ),
                    ),
                    child: Text(theme.actionLabel, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),

          if (suggestions.isNotEmpty && _results.isEmpty && !_loading)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: suggestions
                    .map(
                      (s) => ActionChip(
                        backgroundColor: theme.bgSurface,
                        side: BorderSide(color: theme.borderGlow.withValues(alpha: 0.4)),
                        label: Text(s, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                        onPressed: () {
                          _controller.text = s;
                          _runSearch(s);
                        },
                      ),
                    )
                    .toList(),
              ),
            ),

          if (_loading) LinearProgressIndicator(color: theme.accent, backgroundColor: Colors.transparent),

          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            ),

          Expanded(
            child: _results.isEmpty && !_loading
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Explore Vibes',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _quickMoods.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 2.5,
                        ),
                        itemBuilder: (_, i) {
                          final mood = _quickMoods[i];
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              _controller.text = mood;
                              _runSearch(mood);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              alignment: Alignment.centerLeft,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: LinearGradient(
                                  colors: [
                                    (i.isEven ? theme.accent : theme.accent2).withValues(alpha: 0.28),
                                    theme.bgSurface,
                                  ],
                                ),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                              ),
                              child: Text(
                                mood,
                                style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final track = _results[index];
                      return TrackTile(
                        track: track,
                        isPlaying: player.currentTrack?.id == track.id,
                        onTap: () => player.playTracks(_results, startIndex: index),
                        onMore: () => showTrackOptionsSheet(context, track),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
