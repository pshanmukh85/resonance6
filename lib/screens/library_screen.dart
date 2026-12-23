import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/theme_picker_sheet.dart';
import '../widgets/track_options_sheet.dart';
import '../widgets/track_tile.dart';
import 'downloads_screen.dart';
import 'playlist_detail_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  Future<void> _showCreatePlaylist(BuildContext context) async {
    final controller = TextEditingController();
    final theme = context.read<ThemeProvider>().current;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.bgBase,
        title: const Text('New Playlist', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: theme.accent, foregroundColor: theme.accentFg),
            onPressed: () {
              context.read<LibraryProvider>().createPlaylist(controller.text);
              Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final theme = context.watch<ThemeProvider>().current;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Your Library', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.palette_outlined, color: theme.accent),
                      tooltip: 'Change Theme',
                      onPressed: () => showThemePickerSheet(context),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_rounded, size: 28, color: Colors.white),
                      tooltip: 'Create Playlist',
                      onPressed: () => _showCreatePlaylist(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(colors: [theme.accent, theme.accent2]),
              ),
              child: Icon(Icons.favorite, color: theme.accentFg),
            ),
            title: const Text('Liked Songs', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            subtitle: Text('${lib.likedTracks.length} songs', style: TextStyle(color: Colors.white.withValues(alpha: 0.65))),
            onTap: () {
              if (lib.likedTracks.isNotEmpty) {
                player.playTracks(lib.likedTracks);
              }
            },
          ),
          ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.bgSurface,
                border: Border.all(color: theme.borderGlow.withValues(alpha: 0.5)),
              ),
              child: Icon(Icons.download_done, color: theme.accent),
            ),
            title: const Text('Downloads', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            subtitle: Text('${lib.downloadedTracks.length} offline tracks', style: TextStyle(color: Colors.white.withValues(alpha: 0.65))),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DownloadsScreen()),
            ),
          ),
          ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.bgSurface,
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Icon(Icons.folder_open, color: theme.accent2),
            ),
            title: const Text('Import Local Audio', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            subtitle: const Text('MP3, FLAC, M4A, WAV', style: TextStyle(color: Colors.white60)),
            onTap: () async {
              final count = await lib.importLocalFiles();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(count > 0 ? 'Imported $count local tracks' : 'No files imported')),
                );
              }
            },
          ),
          const Divider(color: Colors.white12, height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: const Text('Playlists', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          if (lib.playlists.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text('No playlists yet. Tap + to create one.', style: TextStyle(color: Colors.white60)),
            )
          else
            ...lib.playlists.map(
              (pl) => ListTile(
                leading: Icon(Icons.queue_music, color: theme.accent),
                title: Text(pl.name, style: const TextStyle(color: Colors.white)),
                subtitle: Text('${pl.trackIds.length} songs', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PlaylistDetailScreen(playlistId: pl.id)),
                ),
              ),
            ),
          if (lib.localTracks.isNotEmpty) ...[
            const Divider(color: Colors.white12, height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text('Local Files', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            ...lib.localTracks.asMap().entries.map(
                  (entry) => TrackTile(
                    track: entry.value,
                    isPlaying: player.currentTrack?.id == entry.value.id,
                    onTap: () => player.playTracks(lib.localTracks, startIndex: entry.key),
                    onMore: () => showTrackOptionsSheet(context, entry.value),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}
