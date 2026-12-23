import 'package:hive_flutter/hive_flutter.dart';

import '../models/playlist.dart';
import '../models/track.dart';

class StorageService {
  static const _tracksBoxName = 'tracks_cache';
  static const _playlistsBoxName = 'playlists';
  static const _prefsBoxName = 'preferences';
  static const _downloadsBoxName = 'downloads';

  late Box<Map> _tracksBox;
  late Box<Map> _playlistsBox;
  late Box<dynamic> _prefsBox;
  late Box<Map> _downloadsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _tracksBox = await Hive.openBox<Map>(_tracksBoxName);
    _playlistsBox = await Hive.openBox<Map>(_playlistsBoxName);
    _prefsBox = await Hive.openBox<dynamic>(_prefsBoxName);
    _downloadsBox = await Hive.openBox<Map>(_downloadsBoxName);
  }

  // Theme
  String getThemeId() {
    return _prefsBox.get('theme_id', defaultValue: 'prism').toString();
  }

  Future<void> setThemeId(String id) async {
    await _prefsBox.put('theme_id', id);
  }

  // Cached metadata
  Future<void> cacheTrack(Track track) async {
    await _tracksBox.put(track.id, track.toMap());
  }

  Track? getCachedTrack(String id) {
    final map = _tracksBox.get(id);
    if (map == null) return null;
    return Track.fromMap(map);
  }

  // Liked songs
  List<String> getLikedIds() {
    return List<String>.from(_prefsBox.get('liked_ids', defaultValue: <String>[]));
  }

  Future<void> saveLikedIds(List<String> ids) async {
    await _prefsBox.put('liked_ids', ids);
  }

  // Listening history
  List<String> getHistoryIds() {
    return List<String>.from(_prefsBox.get('history_ids', defaultValue: <String>[]));
  }

  Future<void> pushHistory(Track track) async {
    await cacheTrack(track);
    final list = getHistoryIds()..remove(track.id);
    list.insert(0, track.id);
    await _prefsBox.put('history_ids', list.take(50).toList());
  }

  // Search history
  List<String> getSearchHistory() {
    return List<String>.from(_prefsBox.get('search_history', defaultValue: <String>[]));
  }

  Future<void> saveSearchHistory(List<String> items) async {
    await _prefsBox.put('search_history', items.take(15).toList());
  }

  // Playlists
  List<Playlist> getPlaylists() {
    return _playlistsBox.values.map((m) => Playlist.fromMap(m)).toList()
      ..sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
  }

  Future<void> savePlaylist(Playlist playlist) async {
    await _playlistsBox.put(playlist.id, playlist.toMap());
  }

  Future<void> deletePlaylist(String id) async {
    await _playlistsBox.delete(id);
  }

  // Offline Downloads map: trackId -> { path, sizeBytes }
  Map<String, Map<String, dynamic>> getDownloads() {
    final result = <String, Map<String, dynamic>>{};
    for (final key in _downloadsBox.keys) {
      final raw = _downloadsBox.get(key);
      if (raw != null) {
        result[key.toString()] = Map<String, dynamic>.from(raw);
      }
    }
    return result;
  }

  String? getDownloadedPath(String trackId) {
    final entry = _downloadsBox.get(trackId);
    return entry?['path']?.toString();
  }

  Future<void> saveDownload(String trackId, String path, int sizeBytes) async {
    await _downloadsBox.put(trackId, {
      'path': path,
      'sizeBytes': sizeBytes,
      'downloadedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> deleteDownload(String trackId) async {
    await _downloadsBox.delete(trackId);
  }

  // Settings
  String getPipedInstanceUrl() {
    return _prefsBox.get('piped_url', defaultValue: 'https://pipedapi.ducks.party').toString();
  }

  Future<void> setPipedInstanceUrl(String url) async {
    await _prefsBox.put('piped_url', url.trim());
  }

  String getAudioSource() {
    return _prefsBox.get('audio_source', defaultValue: 'full').toString();
  }

  Future<void> setAudioSource(String source) async {
    await _prefsBox.put('audio_source', source);
  }
}
