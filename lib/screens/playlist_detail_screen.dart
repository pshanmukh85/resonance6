import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/theme_backdrop.dart';
import '../widgets/track_tile.dart';

class PlaylistDetailScreen extends StatelessWidget {
  final String playlistId;

  const PlaylistDetailScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final player = context.read<PlayerProvider>();
    final theme = context.watch<ThemeProvider>().current;
    final playlist = lib.playlists.where((p) => p.id == playlistId).firstOrNull;

    if (playlist == null) {
      return const ThemeBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: Text('Playlist not found', style: TextStyle(color: Colors.white))),
        ),
      );
    }

    final tracks = lib.tracksForPlaylist(playlist);

    return ThemeBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(playlist.name, style: const TextStyle(color: Colors.white)),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white70),
              onPressed: () {
                lib.deletePlaylist(playlist.id);
                Navigator.pop(context);
              },
            ),
          ],
        ),
        floatingActionButton: tracks.isEmpty
            ? null
            : FloatingActionButton(
                backgroundColor: theme.accent,
                foregroundColor: theme.accentFg,
                onPressed: () => player.playTracks(tracks),
                child: const Icon(Icons.play_arrow_rounded, size: 32),
              ),
        body: tracks.isEmpty
            ? const Center(child: Text('Add songs from Discover or Search.', style: TextStyle(color: Colors.white60)))
            : ListView.builder(
                itemCount: tracks.length,
                itemBuilder: (context, index) => TrackTile(
                  track: tracks[index],
                  onTap: () => player.playTracks(tracks, startIndex: index),
                  onMore: () => lib.removeTrackFromPlaylist(playlist.id, tracks[index].id),
                ),
              ),
      ),
    );
  }
}
