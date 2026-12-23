import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/theme_backdrop.dart';
import '../widgets/track_tile.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final player = context.read<PlayerProvider>();
    final theme = context.watch<ThemeProvider>().current;
    final tracks = lib.downloadedTracks;

    return ThemeBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Downloads', style: TextStyle(color: Colors.white)),
          actions: [
            if (tracks.isNotEmpty)
              TextButton(
                onPressed: () => lib.clearAllDownloads(),
                child: const Text('Clear all', style: TextStyle(color: Colors.redAccent)),
              ),
          ],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.bgSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.borderGlow.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Icon(Icons.storage_rounded, color: theme.accent),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Offline Storage Used', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(
                        '${tracks.length} tracks · ${_formatBytes(lib.totalDownloadedBytes)}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: tracks.isEmpty
                  ? const Center(
                      child: Text('No offline tracks yet. Tap ⋮ on any song to download.', style: TextStyle(color: Colors.white60)),
                    )
                  : ListView.builder(
                      itemCount: tracks.length,
                      itemBuilder: (context, index) {
                        final track = tracks[index];
                        return TrackTile(
                          track: track,
                          onTap: () => player.playTracks(tracks, startIndex: index),
                          onMore: () => lib.deleteDownload(track.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
