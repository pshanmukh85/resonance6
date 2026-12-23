import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/track.dart';
import 'storage_service.dart';

/// Fetches full-length ad-free streams directly on Android via:
/// 1. Saavn 320kbps AAC (https://saavn.sumit.co)
/// 2. Audius full-length MP3 (https://discoveryprovider.audius.co)
/// 3. Optional configurable Piped API fallback
class MusicService {
  final StorageService _storage;

  MusicService(this._storage);

  static const _headers = {
    'User-Agent': 'ResonanceMusicApp/2.0 (Android)',
    'Accept': 'application/json',
  };

  String _decodeEntities(String raw) {
    return raw
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }

  bool _isKaraokeCover(String title, String artist, String query) {
    final q = query.toLowerCase();
    if (RegExp(r'(karaoke|instrumental|cover|tribute|piano version)').hasMatch(q)) {
      return false;
    }
    final hay = '$title $artist'.toLowerCase();
    return RegExp(
      r'(karaoke|originally perf(?:o|or)med by|melody karaoke|piano instrumental version|cover songs collective|karaoke idols|zzang karaoke)',
    ).hasMatch(hay);
  }

  /// Loads live trending tracks for the Home screen.
  Future<List<Track>> fetchDiscoverFeed() async {
    final results = await Future.wait([
      _searchSaavn('top trending hits'),
      _fetchAudiusTrending(),
    ]);

    final saavn = results[0];
    final audius = results[1];
    final seen = <String>{};
    final combined = <Track>[];
    final maxLen = saavn.length > audius.length ? saavn.length : audius.length;

    for (var i = 0; i < maxLen; i++) {
      for (final list in [saavn, audius]) {
        if (i >= list.length) continue;
        final t = list[i];
        if (t.duration.inSeconds < 35) continue;
        final key = '${t.title.toLowerCase()}::${t.artist.toLowerCase()}';
        if (seen.add(key)) {
          combined.add(t);
          await _storage.cacheTrack(t);
        }
      }
    }

    return combined.take(18).toList();
  }

  /// Searches real full-length tracks across Saavn + Audius (or Piped if configured).
  Future<List<Track>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    if (_storage.getAudioSource() == 'piped') {
      return _searchPiped(trimmed);
    }

    final results = await Future.wait([
      _searchSaavn(trimmed),
      _searchAudius(trimmed),
    ]);

    final seen = <String>{};
    final combined = <Track>[];
    for (final t in [...results[0], ...results[1]]) {
      final key = '${t.title.toLowerCase()}::${t.artist.toLowerCase()}';
      if (seen.add(key)) {
        combined.add(t);
        await _storage.cacheTrack(t);
      }
    }
    return combined.take(28).toList();
  }

  Future<List<Track>> _searchSaavn(String query) async {
    try {
      final uri = Uri.parse(
        'https://saavn.sumit.co/api/search/songs?query=${Uri.encodeQueryComponent(query)}&limit=18',
      );
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 9));
      if (res.statusCode != 200) return [];
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>?;
      final rawList = (data?['results'] as List?) ?? const [];

      final tracks = <Track>[];
      for (final raw in rawList) {
        final item = raw as Map<String, dynamic>;
        final id = item['id']?.toString() ?? '';
        final dlList = (item['downloadUrl'] as List?) ?? const [];
        String bestAudio = '';
        for (final q in ['320kbps', '160kbps', '96kbps']) {
          final match = dlList.cast<Map<String, dynamic>>().where((d) => d['quality'] == q);
          if (match.isNotEmpty) {
            bestAudio = match.first['url']?.toString() ?? '';
            break;
          }
        }
        if (bestAudio.isEmpty && dlList.isNotEmpty) {
          bestAudio = (dlList.last as Map<String, dynamic>)['url']?.toString() ?? '';
        }
        if (id.isEmpty || bestAudio.isEmpty) continue;

        final title = _decodeEntities(item['name']?.toString() ?? 'Unknown Title');
        final artistsMap = item['artists'] as Map<String, dynamic>?;
        final primaryArtists = (artistsMap?['primary'] as List?) ?? const [];
        final artist = _decodeEntities(
          primaryArtists
              .map((a) => (a as Map<String, dynamic>)['name']?.toString() ?? '')
              .where((s) => s.isNotEmpty)
              .join(', '),
        );
        final finalArtist = artist.isEmpty ? 'Unknown Artist' : artist;
        if (_isKaraokeCover(title, finalArtist, query)) continue;

        final images = (item['image'] as List?) ?? const [];
        String artwork = '';
        final hiRes = images.cast<Map<String, dynamic>>().where((i) => i['quality'] == '500x500');
        if (hiRes.isNotEmpty) {
          artwork = hiRes.first['url']?.toString() ?? '';
        } else if (images.isNotEmpty) {
          artwork = (images.last as Map<String, dynamic>)['url']?.toString() ?? '';
        }

        final albumMap = item['album'] as Map<String, dynamic>?;
        final album = _decodeEntities(albumMap?['name']?.toString() ?? 'Single');
        final durationSec = int.tryParse(item['duration']?.toString() ?? '0') ?? 0;
        final lang = item['language']?.toString() ?? '';

        tracks.add(
          Track(
            id: 'saavn_$id',
            title: title,
            artist: finalArtist,
            album: album,
            duration: Duration(seconds: durationSec < 0 ? 0 : durationSec),
            artworkUrl: artwork,
            streamUrl: bestAudio,
            genre: lang.isEmpty ? 'Music' : lang[0].toUpperCase() + lang.substring(1),
            year: item['year']?.toString(),
            source: TrackSource.stream,
          ),
        );
      }
      return tracks;
    } catch (_) {
      return [];
    }
  }

  Future<List<Track>> _fetchAudiusTrending() async {
    return _parseAudiusEndpoint(
      'https://discoveryprovider.audius.co/v1/tracks/trending?app_name=resonance&limit=14',
      '',
    );
  }

  Future<List<Track>> _searchAudius(String query) async {
    return _parseAudiusEndpoint(
      'https://discoveryprovider.audius.co/v1/tracks/search?query=${Uri.encodeQueryComponent(query)}&app_name=resonance&limit=14',
      query,
    );
  }

  Future<List<Track>> _parseAudiusEndpoint(String url, String query) async {
    try {
      final res = await http.get(Uri.parse(url), headers: _headers).timeout(const Duration(seconds: 9));
      if (res.statusCode != 200) return [];
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final rawList = (json['data'] as List?) ?? const [];

      final tracks = <Track>[];
      for (final raw in rawList) {
        final item = raw as Map<String, dynamic>;
        final id = item['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final durationSec = (item['duration'] as num?)?.toInt() ?? 0;
        if (durationSec < 35) continue;

        final title = item['title']?.toString() ?? 'Unknown Title';
        final userMap = item['user'] as Map<String, dynamic>?;
        final artist = userMap?['name']?.toString() ?? 'Independent Artist';
        if (_isKaraokeCover(title, artist, query)) continue;

        final artMap = item['artwork'] as Map<String, dynamic>?;
        final artwork = artMap?['480x480']?.toString() ??
            artMap?['1000x1000']?.toString() ??
            artMap?['150x150']?.toString() ??
            '';
        final genre = item['genre']?.toString() ?? 'Music';

        tracks.add(
          Track(
            id: 'audius_$id',
            title: title,
            artist: artist,
            album: query.isEmpty ? '$genre · Trending' : '$genre · Full Stream',
            duration: Duration(seconds: durationSec),
            artworkUrl: artwork,
            streamUrl: 'https://discoveryprovider.audius.co/v1/tracks/$id/stream?app_name=resonance',
            genre: genre,
            year: item['release_date']?.toString().take(4),
            source: TrackSource.stream,
          ),
        );
      }
      return tracks;
    } catch (_) {
      return [];
    }
  }

  Future<List<Track>> _searchPiped(String query) async {
    final base = _storage.getPipedInstanceUrl().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/search?q=${Uri.encodeQueryComponent(query)}&filter=music_songs');
    final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Piped search failed (${res.statusCode})');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final items = (data['items'] as List?) ?? const [];
    final tracks = <Track>[];
    for (final raw in items.take(20)) {
      final item = raw as Map<String, dynamic>;
      final url = item['url']?.toString() ?? '';
      final videoId = Uri.tryParse('https://youtube.com$url')?.queryParameters['v'] ?? '';
      if (videoId.isEmpty) continue;
      final track = Track(
        id: 'piped_$videoId',
        title: item['title']?.toString() ?? 'Unknown Title',
        artist: item['uploaderName']?.toString() ?? 'Unknown Artist',
        album: 'Piped Stream',
        duration: Duration(seconds: (item['duration'] as num?)?.toInt() ?? 0),
        artworkUrl: item['thumbnail']?.toString() ?? '',
        source: TrackSource.piped,
      );
      tracks.add(track);
      await _storage.cacheTrack(track);
    }
    return tracks;
  }

  /// Stream URLs for the same title and artist, used when the first URL fails.
  Future<List<String>> findAlternativeUrls(Track track, {String? exclude}) async {
    String clean(String s) =>
        s.toLowerCase().replaceAll(RegExp(r'''[\s\-_.,:;!?&()\[\]"']+'''), '');
    Set<String> names(String s) =>
        s.split(RegExp(r'[,&]')).map(clean).where((n) => n.isNotEmpty).toSet();

    final query = '${track.title} ${track.artist.split(',').first}';
    final results = await Future.wait([_searchSaavn(query), _searchAudius(query)]);
    final wantedArtists = names(track.artist);

    return results
        .expand((list) => list)
        .where((t) =>
            clean(t.title) == clean(track.title) &&
            names(t.artist).intersection(wantedArtists).isNotEmpty)
        .map((t) => t.streamUrl)
        .whereType<String>()
        .where((url) => url != exclude)
        .take(3)
        .toList();
  }

  /// Resolves a playable audio URL for streaming or offline download.
  Future<String> resolveAudioStreamUrl(Track track) async {
    if (track.localPath != null && track.localPath!.isNotEmpty) {
      return track.localPath!;
    }
    if (track.streamUrl != null && track.streamUrl!.startsWith('http')) {
      return track.streamUrl!;
    }
    if (track.id.startsWith('audius_')) {
      final audiusId = track.id.replaceFirst('audius_', '');
      return 'https://discoveryprovider.audius.co/v1/tracks/$audiusId/stream?app_name=resonance';
    }
    if (track.id.startsWith('piped_')) {
      final videoId = track.id.replaceFirst('piped_', '');
      return _resolvePipedStream(videoId);
    }
    throw Exception('No playable stream URL found for ${track.title}');
  }

  Future<String> _resolvePipedStream(String videoId) async {
    final base = _storage.getPipedInstanceUrl().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/streams/$videoId');
    final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Piped stream lookup failed (${response.statusCode})');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final streams = List<Map<String, dynamic>>.from(data['audioStreams'] ?? const []);
    streams.sort((a, b) => ((b['bitrate'] as num?) ?? 0).compareTo((a['bitrate'] as num?) ?? 0));
    if (streams.isEmpty) throw Exception('No Piped audio stream available.');
    return streams.first['url'].toString();
  }
}

extension _SafeTake on String {
  String take(int count) => length <= count ? this : substring(0, count);
}
