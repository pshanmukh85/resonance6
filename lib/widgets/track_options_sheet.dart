import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/theme_provider.dart';

Future<void> showTrackOptionsSheet(BuildContext context, Track track) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final lib = ctx.watch<LibraryProvider>();
      final player = ctx.read<PlayerProvider>();
      final theme = ctx.watch<ThemeProvider>().current;
      final liked = lib.isLiked(track.id);
      final downloaded = lib.isDownloaded(track.id);
      final downloading = lib.isDownloading(track.id);

      return Container(
        decoration: BoxDecoration(
          color: theme.bgBase.withValues(alpha: 0.96),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: theme.borderGlow.withValues(alpha: 0.45)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                subtitle: Text(track.artist, style: TextStyle(color: Colors.white.withValues(alpha: 0.65))),
              ),
              const Divider(color: Colors.white12, height: 1),
              ListTile(
                leading: Icon(liked ? Icons.favorite : Icons.favorite_border, color: liked ? theme.accent : Colors.white),
                title: Text(liked ? 'Remove from Liked Songs' : 'Save to Liked Songs'),
                onTap: () {
                  lib.toggleLike(track);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.queue_music),
                title: const Text('Add to Up Next Queue'),
                onTap: () {
                  player.addToQueue(track);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added to queue')),
                  );
                },
              ),
              ListTile(
                leading: Icon(
                  downloaded ? Icons.offline_pin : Icons.download_for_offline_outlined,
                  color: downloaded ? theme.accent : Colors.white,
                ),
                title: Text(
                  downloading ? 'Downloading...' : (downloaded ? 'Remove Offline Copy' : 'Download for Offline'),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  if (downloaded) {
                    await lib.deleteDownload(track.id);
                  } else {
                    try {
                      await lib.downloadTrack(track);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Saved "${track.title}" offline')),
                        );
                      }
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Download failed. Try again.')),
                        );
                      }
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: const Text('Add to Playlist'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showPlaylistPicker(context, track);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

void _showPlaylistPicker(BuildContext context, Track track) {
  final lib = context.read<LibraryProvider>();
  final theme = context.read<ThemeProvider>().current;
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: theme.bgBase.withValues(alpha: 0.96),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Choose Playlist', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          if (lib.playlists.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Create a playlist in Your Library first.', style: TextStyle(color: Colors.white60)),
            )
          else
            ...lib.playlists.map(
              (pl) => ListTile(
                leading: Icon(Icons.queue_music, color: theme.accent),
                title: Text(pl.name, style: const TextStyle(color: Colors.white)),
                onTap: () {
                  lib.addTrackToPlaylist(pl.id, track);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Added to ${pl.name}')),
                  );
                },
              ),
            ),
        ],
      ),
    ),
  );
}
