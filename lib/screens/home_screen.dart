import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/theme_provider.dart';
import '../services/music_service.dart';
import '../widgets/theme_picker_sheet.dart';
import '../widgets/track_options_sheet.dart';
import '../widgets/track_tile.dart';
import 'downloads_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenLibrary;

  const HomeScreen({
    super.key,
    required this.onOpenSearch,
    required this.onOpenLibrary,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Track> _discoverTracks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDiscover();
  }

  Future<void> _loadDiscover() async {
    setState(() => _loading = true);
    try {
      final list = await context.read<MusicService>().fetchDiscoverFeed();
      if (mounted) {
        setState(() {
          _discoverTracks = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().current;
    final lib = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final recents = lib.recentTracks;
    final featured = _discoverTracks.isNotEmpty ? _discoverTracks.first : (recents.isNotEmpty ? recents.first : null);

    return SafeArea(
      child: RefreshIndicator(
        color: theme.accent,
        onRefresh: _loadDiscover,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // Resonance top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [theme.accent, theme.accent2]),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.graphic_eq_rounded, color: theme.accentFg, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Resonance',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        Text(
                          theme.worldLabel,
                          style: TextStyle(fontSize: 11.5, color: theme.accent.withValues(alpha: 0.9)),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => showThemePickerSheet(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: theme.borderGlow),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: Icon(Icons.palette_outlined, size: 16, color: theme.accent),
                    label: Text(theme.name, style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),

            // Featured hero card
            if (_loading && featured == null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                height: 170,
                decoration: BoxDecoration(
                  color: theme.bgSurface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Center(child: CircularProgressIndicator(color: theme.accent)),
              )
            else if (featured != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.accent.withValues(alpha: 0.30),
                      theme.bgSurface.withValues(alpha: 0.92),
                    ],
                  ),
                  border: Border.all(color: theme.borderGlow.withValues(alpha: 0.6)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NOW TRENDING',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.bold,
                              color: theme.accent,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            featured.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            featured.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13.5, color: Colors.white.withValues(alpha: 0.75)),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => player.playTracks(
                                  _discoverTracks.isNotEmpty ? _discoverTracks : recents,
                                  startIndex: 0,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.accent,
                                  foregroundColor: theme.accentFg,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                ),
                                icon: const Icon(Icons.play_arrow_rounded, size: 22),
                                label: const Text('Play', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () => lib.toggleLike(featured),
                                icon: Icon(
                                  lib.isLiked(featured.id) ? Icons.favorite : Icons.favorite_border,
                                  color: lib.isLiked(featured.id) ? theme.accent : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 112,
                        height: 112,
                        child: featured.artworkUrl.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: featured.artworkUrl,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => _fallbackHeroArt(theme.accent),
                              )
                            : _fallbackHeroArt(theme.accent),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Quick shortcuts row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _shortcutCard(
                    label: 'Playlists',
                    sub: '${lib.playlists.length} saved',
                    icon: Icons.queue_music_rounded,
                    color: theme.accent,
                    bg: theme.bgSurface,
                    onTap: widget.onOpenLibrary,
                  ),
                  const SizedBox(width: 10),
                  _shortcutCard(
                    label: 'Offline',
                    sub: '${lib.downloadedTracks.length} cached',
                    icon: Icons.download_done_rounded,
                    color: theme.accent2,
                    bg: theme.bgSurface,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const DownloadsScreen()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _shortcutCard(
                    label: 'Themes',
                    sub: theme.name,
                    icon: Icons.auto_awesome_rounded,
                    color: theme.accent3,
                    bg: theme.bgSurface,
                    onTap: () => showThemePickerSheet(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Trending Now section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Trending Now',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  TextButton(
                    onPressed: widget.onOpenSearch,
                    child: Text('Search more', style: TextStyle(color: theme.accent, fontSize: 12.5)),
                  ),
                ],
              ),
            ),
            if (!_loading && _discoverTracks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.bgSurface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Could not load trending tracks right now.',
                        style: TextStyle(color: Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _loadDiscover,
                        style: ElevatedButton.styleFrom(backgroundColor: theme.accent, foregroundColor: theme.accentFg),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._discoverTracks.asMap().entries.map((entry) {
                final t = entry.value;
                return TrackTile(
                  track: t,
                  isPlaying: player.currentTrack?.id == t.id,
                  onTap: () => player.playTracks(_discoverTracks, startIndex: entry.key),
                  onMore: () => showTrackOptionsSheet(context, t),
                );
              }),

            if (recents.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(
                  'Recently Played',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              ...recents.take(6).toList().asMap().entries.map((entry) {
                final t = entry.value;
                return TrackTile(
                  track: t,
                  isPlaying: player.currentTrack?.id == t.id,
                  onTap: () => player.playTracks(recents, startIndex: entry.key),
                  onMore: () => showTrackOptionsSheet(context, t),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _shortcutCard({
    required String label,
    required String sub,
    required IconData icon,
    required Color color,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bg.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white)),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.6))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackHeroArt(Color accent) => Container(
        color: accent.withValues(alpha: 0.25),
        child: Icon(Icons.music_note_rounded, size: 48, color: accent),
      );
}
