import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lyric_line.dart';
import '../providers/theme_provider.dart';

class LyricsView extends StatelessWidget {
  final LyricsResult? lyrics;
  final bool loading;
  final Duration position;
  final ValueChanged<Duration>? onSeek;

  const LyricsView({
    super.key,
    required this.lyrics,
    required this.loading,
    required this.position,
    this.onSeek,
  });

  int _activeIndex(List<LyricLine> lines) {
    var active = -1;
    for (var i = 0; i < lines.length; i++) {
      if (position >= lines[i].timestamp) {
        active = i;
      } else {
        break;
      }
    }
    return active;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().current;

    if (loading) {
      return Center(child: CircularProgressIndicator(color: theme.accent));
    }
    if (lyrics == null || !lyrics!.found) {
      return Center(
        child: Text(
          'No lyrics found on lrclib.net for this track.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 14),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (lyrics!.instrumental) {
      return Center(
        child: Text(
          'Instrumental Track',
          style: TextStyle(color: theme.accent, fontSize: 18, fontWeight: FontWeight.w600),
        ),
      );
    }
    if (lyrics!.hasSynced) {
      final activeIdx = _activeIndex(lyrics!.syncedLines);
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        itemCount: lyrics!.syncedLines.length,
        itemBuilder: (context, index) {
          final line = lyrics!.syncedLines[index];
          final isCurrent = index == activeIdx;
          return GestureDetector(
            onTap: () => onSeek?.call(line.timestamp),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                line.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isCurrent ? 21 : 16,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                  color: isCurrent ? theme.accent : Colors.white.withValues(alpha: 0.45),
                ),
              ),
            ),
          );
        },
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Text(
        lyrics!.plainLyrics ?? '',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 16, height: 1.7),
      ),
    );
  }
}
