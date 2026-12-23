import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/lyric_line.dart';
import '../models/track.dart';
import '../services/audio_handler.dart';
import '../services/lyrics_service.dart';
import '../services/storage_service.dart';

enum RepeatMode { off, all, one }

class PlayerProvider extends ChangeNotifier {
  final ResonanceAudioHandler handler;
  final StorageService _storage;
  final LyricsService _lyricsService = LyricsService();

  bool _isPlaying = false;
  bool _isLoading = false;
  String? _errorMessage;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _speed = 1.0;
  bool _shuffle = false;
  RepeatMode _repeatMode = RepeatMode.off;

  Track? _currentTrack;
  LyricsResult? _lyrics;
  bool _loadingLyrics = false;
  Timer? _sleepTimer;
  DateTime? _sleepEndAt;

  StreamSubscription? _playingSub;
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;
  StreamSubscription? _mediaSub;

  PlayerProvider(this.handler, this._storage) {
    _playingSub = handler.player.playingStream.listen((playing) {
      _isPlaying = playing;
      notifyListeners();
    });
    _posSub = handler.player.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });
    _durSub = handler.player.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        notifyListeners();
      }
    });
    _mediaSub = handler.mediaItem.listen((item) {
      final track = handler.currentTrack;
      if (track != null && track.id != _currentTrack?.id) {
        _currentTrack = track;
        _duration = track.duration;
        _loadLyrics(track);
        notifyListeners();
      }
    });
  }

  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Duration get position => _position;
  Duration get duration => _duration;
  double get speed => _speed;
  bool get shuffle => _shuffle;
  RepeatMode get repeatMode => _repeatMode;
  Track? get currentTrack => _currentTrack;
  List<Track> get queueTracks => handler.queueTracks;
  int get currentIndex => handler.currentIndex;
  LyricsResult? get lyrics => _lyrics;
  bool get loadingLyrics => _loadingLyrics;
  DateTime? get sleepEndAt => _sleepEndAt;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> playTracks(List<Track> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    _isLoading = true;
    _errorMessage = null;
    _currentTrack = tracks[startIndex.clamp(0, tracks.length - 1)];
    _duration = _currentTrack!.duration;
    notifyListeners();
    try {
      await handler.playTracks(tracks, startIndex: startIndex);
      unawaited(_loadLyrics(_currentTrack!));
    } on PlayerInterruptedException {
      // Another song was chosen while this one was loading.
    } catch (e) {
      _errorMessage = await _describeError(e, _currentTrack);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> playAtIndex(int index) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await handler.playAtIndex(index);
      _currentTrack = handler.currentTrack;
      if (_currentTrack != null) {
        unawaited(_loadLyrics(_currentTrack!));
      }
    } on PlayerInterruptedException {
      // Another song was chosen while this one was loading.
    } catch (e) {
      _errorMessage = await _describeError(e, handler.currentTrack);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Says "no internet" only when a DNS lookup also fails.
  Future<String> _describeError(Object error, Track? track) async {
    final name = track?.title ?? 'this song';
    try {
      await InternetAddress.lookup('example.com').timeout(const Duration(seconds: 4));
    } catch (_) {
      return 'No internet connection. Could not play "$name".';
    }
    final String reason;
    if (error is TimeoutException) {
      reason = 'the music server took too long to respond';
    } else if (error is PlayerException) {
      reason = 'audio error ${error.code}: ${error.message}';
    } else {
      reason = error.toString().replaceFirst('Exception: ', '');
    }
    return 'Could not play "$name": $reason';
  }

  Future<void> addToQueue(Track track) async {
    await _storage.cacheTrack(track);
    await handler.appendToQueue(track);
    notifyListeners();
  }

  void reorderQueue(int oldIndex, int newIndex) {
    handler.reorderQueue(oldIndex, newIndex);
    notifyListeners();
  }

  void removeAtQueueIndex(int index) {
    handler.removeAtQueueIndex(index);
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await handler.pause();
    } else {
      await handler.play();
    }
  }

  Future<void> seek(Duration position) => handler.seek(position);

  Future<void> skipNext() async {
    final list = handler.queueTracks;
    if (list.isEmpty) return;
    if (_repeatMode == RepeatMode.one) {
      await handler.seek(Duration.zero);
      await handler.play();
      return;
    }
    if (_shuffle && list.length > 1) {
      final rng = Random();
      var idx = handler.currentIndex;
      while (idx == handler.currentIndex) {
        idx = rng.nextInt(list.length);
      }
      await playAtIndex(idx);
      return;
    }
    if (handler.currentIndex + 1 < list.length) {
      await playAtIndex(handler.currentIndex + 1);
    } else if (_repeatMode == RepeatMode.all) {
      await playAtIndex(0);
    }
  }

  Future<void> skipPrevious() => handler.skipToPrevious();

  void toggleShuffle() {
    _shuffle = !_shuffle;
    notifyListeners();
  }

  void cycleRepeatMode() {
    _repeatMode = RepeatMode.values[(_repeatMode.index + 1) % RepeatMode.values.length];
    notifyListeners();
  }

  Future<void> setSpeed(double value) async {
    _speed = value;
    await handler.setSpeed(value);
    notifyListeners();
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepEndAt = null;
    if (duration != null) {
      _sleepEndAt = DateTime.now().add(duration);
      _sleepTimer = Timer(duration, () {
        handler.pause();
        _sleepEndAt = null;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  Future<void> _loadLyrics(Track track) async {
    _loadingLyrics = true;
    _lyrics = null;
    notifyListeners();
    final res = await _lyricsService.fetchLyrics(track);
    if (_currentTrack?.id == track.id) {
      _lyrics = res;
      _loadingLyrics = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _playingSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _mediaSub?.cancel();
    _sleepTimer?.cancel();
    super.dispose();
  }
}
