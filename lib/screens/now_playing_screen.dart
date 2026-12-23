import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/lyrics_view.dart';
import '../widgets/queue_sheet.dart';
import '../widgets/theme_backdrop.dart';
import '../widgets/theme_picker_sheet.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  bool _showLyrics = false;

  String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  void _showSleepTimerDialog(BuildContext context, PlayerProvider player) {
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
              child: Text('Sleep Timer', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            for (final mins in [0, 15, 30, 45, 60])
              ListTile(
                title: Text(mins == 0 ? 'Off' : '$mins minutes', style: const TextStyle(color: Colors.white)),
                onTap: () {
                  player.setSleepTimer(mins == 0 ? null : Duration(minutes: mins));
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showSpeedDialog(BuildContext context, PlayerProvider player) {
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
              child: Text('Playback Speed', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            for (final sp in [0.75, 1.0, 1.25, 1.5, 2.0])
              ListTile(
                title: Text('${sp}x', style: const TextStyle(color: Colors.white)),
                trailing: player.speed == sp ? Icon(Icons.check, color: theme.accent) : null,
                onTap: () {
                  player.setSpeed(sp);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final lib = context.watch<LibraryProvider>();
    final theme = context.watch<ThemeProvider>().current;
    final track = player.currentTrack;

    if (track == null) {
      return const ThemeBackdrop(
        child: Scaffold(backgroundColor: Colors.transparent, body: Center(child: Text('Nothing playing', style: TextStyle(color: Colors.white)))),
      );
    }

    final maxMs = player.duration.inMilliseconds.clamp(1, 1 << 30).toDouble();
    final curMs = player.position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();
    final liked = lib.isLiked(track.id);
    final downloaded = lib.isDownloaded(track.id);

    return ThemeBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            children: [
              Text(
                'PLAYING IN ${theme.name.toUpperCase()}',
                style: TextStyle(fontSize: 10.5, letterSpacing: 1.4, color: theme.accent),
              ),
              Text(
                track.album,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(Icons.palette_outlined, color: theme.accent),
              onPressed: () => showThemePickerSheet(context),
            ),
            IconButton(
              icon: const Icon(Icons.queue_music_rounded, color: Colors.white),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const QueueSheet(),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Expanded(
                child: _showLyrics
                    ? LyricsView(
                        lyrics: player.lyrics,
                        loading: player.loadingLyrics,
                        position: player.position,
                        onSeek: player.seek,
                      )
                    : Center(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: theme.accent.withValues(alpha: 0.32),
                                blurRadius: 34,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: track.artworkUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: track.artworkUrl,
                                      fit: BoxFit.cover,
                                      errorWidget: (_, __, ___) => _placeholder(theme.accent),
                                    )
                                  : _placeholder(theme.accent),
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          track.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.72)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(liked ? Icons.favorite : Icons.favorite_border, color: liked ? theme.accent : Colors.white),
                    onPressed: () => lib.toggleLike(track),
                  ),
                  IconButton(
                    icon: Icon(
                      downloaded ? Icons.offline_pin : Icons.download_for_offline_outlined,
                      color: downloaded ? theme.accent : Colors.white,
                    ),
                    onPressed: () => downloaded ? lib.deleteDownload(track.id) : lib.downloadTrack(track),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  trackHeight: 3.5,
                  activeTrackColor: theme.accent,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: theme.accent,
                ),
                child: Slider(
                  value: curMs,
                  min: 0,
                  max: maxMs,
                  onChanged: (v) => player.seek(Duration(milliseconds: v.round())),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_fmt(player.position), style: const TextStyle(fontSize: 12, color: Colors.white60)),
                  Text(_fmt(player.duration), style: const TextStyle(fontSize: 12, color: Colors.white60)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.shuffle_rounded, color: player.shuffle ? theme.accent : Colors.white70),
                    onPressed: player.toggleShuffle,
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_previous_rounded, size: 36, color: Colors.white),
                    onPressed: player.skipPrevious,
                  ),
                  GestureDetector(
                    onTap: player.togglePlayPause,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [theme.accent, theme.accent2]),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: theme.accent.withValues(alpha: 0.45),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                      child: player.isLoading
                          ? Padding(
                              padding: const EdgeInsets.all(20),
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: theme.accentFg),
                            )
                          : Icon(
                              player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              size: 40,
                              color: theme.accentFg,
                            ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next_rounded, size: 36, color: Colors.white),
                    onPressed: player.skipNext,
                  ),
                  IconButton(
                    icon: Icon(
                      player.repeatMode == RepeatMode.one ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                      color: player.repeatMode == RepeatMode.off ? Colors.white70 : theme.accent,
                    ),
                    onPressed: player.cycleRepeatMode,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => _showLyrics = !_showLyrics),
                    icon: Icon(Icons.lyrics_outlined, color: _showLyrics ? theme.accent : Colors.white70, size: 18),
                    label: Text('Lyrics', style: TextStyle(color: _showLyrics ? theme.accent : Colors.white70)),
                  ),
                  TextButton.icon(
                    onPressed: () => _showSleepTimerDialog(context, player),
                    icon: Icon(Icons.bedtime_outlined, color: player.sleepEndAt != null ? theme.accent : Colors.white70, size: 18),
                    label: Text('Timer', style: TextStyle(color: player.sleepEndAt != null ? theme.accent : Colors.white70)),
                  ),
                  TextButton.icon(
                    onPressed: () => _showSpeedDialog(context, player),
                    icon: const Icon(Icons.speed_rounded, color: Colors.white70, size: 18),
                    label: Text('${player.speed}x', style: const TextStyle(color: Colors.white70)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(Color accent) => Container(
        color: accent.withValues(alpha: 0.2),
        child: Icon(Icons.music_note_rounded, size: 84, color: accent),
      );
}
