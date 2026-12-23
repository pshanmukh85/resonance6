import 'dart:async';
import 'dart:io';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import '../models/track.dart';
import 'download_service.dart';
import 'music_service.dart';
import 'storage_service.dart';

class ResonanceAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final AudioPlayer player = AudioPlayer();
  final StorageService storage;
  final DownloadService downloadService;
  final MusicService musicService;

  final List<Track> _queueTracks = [];
  int _currentIndex = -1;
  int _loadToken = 0;

  ResonanceAudioHandler({
    required this.storage,
    required this.downloadService,
    required this.musicService,
  }) {
    _initAudioSession();

    player.playbackEventStream.listen(
      _broadcastState,
      onError: (Object e, StackTrace s) => print('Resonance player error: $e'),
    );
    player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        skipToNext();
      }
    });
  }

  List<Track> get queueTracks => List.unmodifiable(_queueTracks);
  int get currentIndex => _currentIndex;
  Track? get currentTrack =>
      (_currentIndex >= 0 && _currentIndex < _queueTracks.length) ? _queueTracks[_currentIndex] : null;

  Future<void> _initAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  }

  Future<void> playTracks(List<Track> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    _queueTracks
      ..clear()
      ..addAll(tracks);
    _currentIndex = startIndex.clamp(0, tracks.length - 1);
    queue.add(_queueTracks.map(_toMediaItem).toList());
    await _loadCurrentAndPlay();
  }

  Future<void> playAtIndex(int index) async {
    if (index < 0 || index >= _queueTracks.length) return;
    _currentIndex = index;
    await _loadCurrentAndPlay();
  }

  Future<void> appendToQueue(Track track) async {
    _queueTracks.add(track);
    queue.add(_queueTracks.map(_toMediaItem).toList());
  }

  void reorderQueue(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) newIndex -= 1;
    final moved = _queueTracks.removeAt(oldIndex);
    _queueTracks.insert(newIndex, moved);
    if (_currentIndex == oldIndex) {
      _currentIndex = newIndex;
    } else if (oldIndex < _currentIndex && newIndex >= _currentIndex) {
      _currentIndex -= 1;
    } else if (oldIndex > _currentIndex && newIndex <= _currentIndex) {
      _currentIndex += 1;
    }
    queue.add(_queueTracks.map(_toMediaItem).toList());
  }

  void removeAtQueueIndex(int index) {
    if (index < 0 || index >= _queueTracks.length) return;
    _queueTracks.removeAt(index);
    if (index < _currentIndex) {
      _currentIndex -= 1;
    } else if (index == _currentIndex) {
      _currentIndex = _currentIndex.clamp(0, _queueTracks.isEmpty ? -1 : _queueTracks.length - 1);
    }
    queue.add(_queueTracks.map(_toMediaItem).toList());
  }

  Future<void> _loadCurrentAndPlay() async {
    final track = currentTrack;
    if (track == null) return;
    // A newer tap makes this load obsolete; its errors must not reach the UI.
    final token = ++_loadToken;
    bool stale() => token != _loadToken;

    try {
      await player.pause();
      mediaItem.add(_toMediaItem(track));
      await storage.pushHistory(track);

      for (final path in [storage.getDownloadedPath(track.id), track.localPath]) {
        if (path != null && path.isNotEmpty && await File(path).exists()) {
          if (stale()) return;
          await player.setFilePath(path);
          _startPlayback(stale);
          return;
        }
      }

      Object firstError;
      String? failedUrl;
      try {
        failedUrl = await musicService.resolveAudioStreamUrl(track);
        if (stale()) return;
        await _openUrl(failedUrl);
        _startPlayback(stale);
        return;
      } catch (e) {
        if (stale()) return;
        print('Resonance: "${track.title}" failed. URL: $failedUrl Error: $e');
        firstError = e;
      }

      // Backup: the same song from a fresh search (also replaces expired links).
      final backups = await musicService.findAlternativeUrls(track, exclude: failedUrl);
      for (final url in backups) {
        if (stale()) return;
        try {
          await _openUrl(url);
          _startPlayback(stale);
          return;
        } catch (e) {
          print('Resonance: backup failed. URL: $url Error: $e');
        }
      }
      throw firstError;
    } catch (_) {
      if (stale()) return;
      rethrow;
    }
  }

  Future<void> _openUrl(String url) async {
    await player
        .setUrl(url, headers: const {'User-Agent': 'ResonanceMusicApp/2.0 (Android)'})
        .timeout(const Duration(seconds: 15));
  }

  // play() only completes when playback pauses or ends, so it is not awaited.
  void _startPlayback(bool Function() stale) {
    if (stale()) return;
    unawaited(player.play().catchError((Object e) => print('Resonance play error: $e')));
  }

  MediaItem _toMediaItem(Track t) => MediaItem(
        id: t.id,
        title: t.title,
        artist: t.artist,
        album: t.album,
        duration: t.duration == Duration.zero ? null : t.duration,
        artUri: t.artworkUrl.isNotEmpty ? Uri.tryParse(t.artworkUrl) : null,
      );

  void _broadcastState(PlaybackEvent event) {
    final playing = player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          playing ? MediaControl.pause : MediaControl.play,
          MediaControl.skipToNext,
          MediaControl.stop,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: const {
          ProcessingState.idle: AudioProcessingState.idle,
          ProcessingState.loading: AudioProcessingState.loading,
          ProcessingState.buffering: AudioProcessingState.buffering,
          ProcessingState.ready: AudioProcessingState.ready,
          ProcessingState.completed: AudioProcessingState.completed,
        }[player.processingState]!,
        playing: playing,
        updatePosition: player.position,
        bufferedPosition: player.bufferedPosition,
        speed: player.speed,
        queueIndex: _currentIndex >= 0 ? _currentIndex : null,
      ),
    );
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> stop() => player.stop();

  @override
  Future<void> skipToNext() async {
    if (_queueTracks.isEmpty) return;
    final next = _currentIndex + 1;
    if (next < _queueTracks.length) {
      await playAtIndex(next);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (player.position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      await playAtIndex(_currentIndex - 1);
    }
  }

  @override
  Future<void> setSpeed(double speed) => player.setSpeed(speed);
}
