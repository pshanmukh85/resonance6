import 'package:flutter/material.dart';

import '../models/playlist.dart';
import '../models/track.dart';
import '../services/download_service.dart';
import '../services/local_audio_service.dart';
import '../services/storage_service.dart';

class LibraryProvider extends ChangeNotifier {
  final StorageService _storage;
  final DownloadService _downloadService;
  final LocalAudioService _localService = LocalAudioService();

  List<String> _likedIds = [];
  List<String> _historyIds = [];
  List<String> _searchHistory = [];
  List<Playlist> _playlists = [];
  List<Track> _localTracks = [];
  Map<String, Map<String, dynamic>> _downloads = {};
  final Set<String> _downloadingIds = {};

  LibraryProvider(this._storage, this._downloadService);

  List<Playlist> get playlists => _playlists;
  List<String> get searchHistory => _searchHistory;
  List<Track> get localTracks => _localTracks;
  Set<String> get downloadingIds => _downloadingIds;
  int get totalDownloadedBytes => _downloadService.getTotalDownloadedBytes();

  List<Track> get likedTracks => _likedIds
      .map(_storage.getCachedTrack)
      .whereType<Track>()
      .toList();

  List<Track> get recentTracks => _historyIds
      .map(_storage.getCachedTrack)
      .whereType<Track>()
      .toList();

  List<Track> get downloadedTracks => _downloads.keys
      .map(_storage.getCachedTrack)
      .whereType<Track>()
      .toList();

  bool isLiked(String trackId) => _likedIds.contains(trackId);
  bool isDownloaded(String trackId) => _downloads.containsKey(trackId);
  bool isDownloading(String trackId) => _downloadingIds.contains(trackId);

  void loadAll() {
    _likedIds = _storage.getLikedIds();
    _historyIds = _storage.getHistoryIds();
    _searchHistory = _storage.getSearchHistory();
    _playlists = _storage.getPlaylists();
    _downloads = _storage.getDownloads();
    notifyListeners();
  }

  void refreshHistory() {
    _historyIds = _storage.getHistoryIds();
    notifyListeners();
  }

  Future<void> toggleLike(Track track) async {
    await _storage.cacheTrack(track);
    if (_likedIds.contains(track.id)) {
      _likedIds.remove(track.id);
    } else {
      _likedIds.insert(0, track.id);
    }
    await _storage.saveLikedIds(_likedIds);
    notifyListeners();
  }

  Future<void> addSearchHistory(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _searchHistory = [trimmed, ..._searchHistory.where((q) => q.toLowerCase() != trimmed.toLowerCase())]
        .take(12)
        .toList();
    await _storage.saveSearchHistory(_searchHistory);
    notifyListeners();
  }

  Future<void> createPlaylist(String name, {String description = ''}) async {
    final playlist = Playlist(
      id: 'pl_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'My Playlist' : name.trim(),
      description: description.trim(),
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _storage.savePlaylist(playlist);
    _playlists = _storage.getPlaylists();
    notifyListeners();
  }

  Future<void> deletePlaylist(String id) async {
    await _storage.deletePlaylist(id);
    _playlists = _storage.getPlaylists();
    notifyListeners();
  }

  Future<void> addTrackToPlaylist(String playlistId, Track track) async {
    await _storage.cacheTrack(track);
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final pl = _playlists[idx];
    if (pl.trackIds.contains(track.id)) return;
    final updated = pl.copyWith(trackIds: [...pl.trackIds, track.id]);
    await _storage.savePlaylist(updated);
    _playlists = _storage.getPlaylists();
    notifyListeners();
  }

  Future<void> removeTrackFromPlaylist(String playlistId, String trackId) async {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final pl = _playlists[idx];
    final updated = pl.copyWith(trackIds: pl.trackIds.where((id) => id != trackId).toList());
    await _storage.savePlaylist(updated);
    _playlists = _storage.getPlaylists();
    notifyListeners();
  }

  List<Track> tracksForPlaylist(Playlist playlist) {
    return playlist.trackIds.map(_storage.getCachedTrack).whereType<Track>().toList();
  }

  Future<void> downloadTrack(Track track) async {
    if (_downloadingIds.contains(track.id)) return;
    _downloadingIds.add(track.id);
    notifyListeners();
    try {
      await _downloadService.downloadTrack(track);
      _downloads = _storage.getDownloads();
    } finally {
      _downloadingIds.remove(track.id);
      notifyListeners();
    }
  }

  Future<void> deleteDownload(String trackId) async {
    await _downloadService.deleteDownload(trackId);
    _downloads = _storage.getDownloads();
    notifyListeners();
  }

  Future<void> clearAllDownloads() async {
    await _downloadService.clearAllDownloads();
    _downloads = {};
    notifyListeners();
  }

  Future<int> importLocalFiles() async {
    final imported = await _localService.pickLocalAudioFiles();
    for (final t in imported) {
      await _storage.cacheTrack(t);
    }
    final existingIds = _localTracks.map((t) => t.id).toSet();
    final fresh = imported.where((t) => !existingIds.contains(t.id)).toList();
    _localTracks = [...fresh, ..._localTracks];
    notifyListeners();
    return fresh.length;
  }
}
