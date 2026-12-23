import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../providers/library_provider.dart';
import '../providers/theme_provider.dart';

class TrackTile extends StatelessWidget {
  final Track track;
  final bool isPlaying;
  final VoidCallback onTap;
  final VoidCallback? onMore;

  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.isPlaying = false,
    this.onMore,
  });

  String _formatDuration(Duration d) {
    if (d == Duration.zero) return '';
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().current;
    final isDownloaded = context.watch<LibraryProvider>().isDownloaded(track.id);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: isPlaying ? theme.accent.withValues(alpha: 0.14) : theme.bgSurface.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPlaying ? theme.accent.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 50,
            height: 50,
            child: track.artworkUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: track.artworkUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _fallbackArt(theme.accent),
                  )
                : _fallbackArt(theme.accent),
          ),
        ),
        title: Text(
          track.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isPlaying ? theme.accent : Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
        subtitle: Row(
          children: [
            if (isDownloaded) ...[
              Icon(Icons.offline_pin, size: 14, color: theme.accent),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text(
                track.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12.5),
              ),
            ),
            if (track.duration != Duration.zero)
              Text(
                _formatDuration(track.duration),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.48), fontSize: 11.5),
              ),
          ],
        ),
        trailing: onMore != null
            ? IconButton(
                icon: Icon(Icons.more_vert, color: Colors.white.withValues(alpha: 0.72), size: 20),
                onPressed: onMore,
              )
            : Icon(Icons.play_arrow_rounded, color: isPlaying ? theme.accent : Colors.white70),
      ),
    );
  }

  Widget _fallbackArt(Color accent) => Container(
        color: accent.withValues(alpha: 0.2),
        child: Icon(Icons.music_note, color: accent),
      );
}
