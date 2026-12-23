import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/lyric_line.dart';
import '../models/track.dart';

class LyricsService {
  static final RegExp _lrcRegex = RegExp(r'\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\]');

  Future<LyricsResult> fetchLyrics(Track track) async {
    try {
      final params = <String, String>{
        'track_name': track.title,
        'artist_name': track.artist,
      };
      if (track.duration.inSeconds > 0) {
        params['duration'] = track.duration.inSeconds.toString();
      }
      final uri = Uri.https('lrclib.net', '/api/get', params);
      final response = await http
          .get(uri, headers: {'User-Agent': 'ResonanceMusic/2.0'})
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return _buildResult(data);
      }

      final query = '${track.title} ${track.artist}'.trim();
      final searchUri = Uri.https('lrclib.net', '/api/search', {'q': query});
      final searchRes = await http
          .get(searchUri, headers: {'User-Agent': 'ResonanceMusic/2.0'})
          .timeout(const Duration(seconds: 8));
      if (searchRes.statusCode == 200) {
        final list = jsonDecode(searchRes.body) as List;
        if (list.isNotEmpty) {
          final synced = list.cast<Map<String, dynamic>>().firstWhere(
                (item) => item['syncedLyrics'] != null && item['syncedLyrics'].toString().isNotEmpty,
                orElse: () => list.first as Map<String, dynamic>,
              );
          return _buildResult(synced);
        }
      }
    } catch (_) {
      // Return graceful empty state on offline/network error
    }
    return const LyricsResult(found: false);
  }

  LyricsResult _buildResult(Map<String, dynamic> data) {
    final syncedRaw = data['syncedLyrics']?.toString();
    final plainRaw = data['plainLyrics']?.toString();
    final instrumental = data['instrumental'] == true;
    final parsed = parseLrc(syncedRaw);
    return LyricsResult(
      found: instrumental || parsed.isNotEmpty || (plainRaw?.isNotEmpty ?? false),
      instrumental: instrumental,
      syncedLines: parsed,
      plainLyrics: plainRaw,
    );
  }

  static List<LyricLine> parseLrc(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final lines = <LyricLine>[];
    for (final rawLine in raw.split(RegExp(r'\r?\n'))) {
      final matches = _lrcRegex.allMatches(rawLine).toList();
      if (matches.isEmpty) continue;
      final text = rawLine.replaceAll(_lrcRegex, '').trim();
      if (text.isEmpty) continue;
      for (final match in matches) {
        final mins = int.parse(match.group(1)!);
        final secs = int.parse(match.group(2)!);
        final fracStr = match.group(3) ?? '0';
        final millis = (int.parse(fracStr) * 1000 ~/ _pow10(fracStr.length));
        lines.add(
          LyricLine(
            timestamp: Duration(minutes: mins, seconds: secs, milliseconds: millis),
            text: text,
          ),
        );
      }
    }
    lines.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return lines;
  }

  static int _pow10(int exp) {
    var result = 1;
    for (var i = 0; i < exp; i++) {
      result *= 10;
    }
    return result;
  }
}
