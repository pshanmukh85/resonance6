import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

import '../models/track.dart';

class LocalAudioService {
  static const allowedExtensions = ['mp3', 'flac', 'm4a', 'wav', 'ogg', 'aac'];

  Future<bool> requestAudioPermission() async {
    if (Platform.isAndroid) {
      final audioStatus = await Permission.audio.request();
      if (audioStatus.isGranted) return true;
      final storageStatus = await Permission.storage.request();
      return storageStatus.isGranted;
    }
    return true;
  }

  Future<List<Track>> pickLocalAudioFiles() async {
    final granted = await requestAudioPermission();
    if (!granted) return [];

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      allowMultiple: true,
    );
    if (result == null) return [];

    final tracks = <Track>[];
    for (final file in result.files) {
      final path = file.path;
      if (path == null || path.isEmpty) continue;
      final parsed = _parseName(p.basenameWithoutExtension(file.name));
      tracks.add(
        Track(
          id: 'local_${path.hashCode.abs()}',
          title: parsed.$1,
          artist: parsed.$2,
          album: 'Local Files',
          duration: Duration.zero,
          artworkUrl: '',
          source: TrackSource.local,
          localPath: path,
        ),
      );
    }
    return tracks;
  }

  (String, String) _parseName(String raw) {
    final clean = raw.replaceAll('_', ' ').trim();
    final parts = clean.split(RegExp(r'\s+[-–—]\s+'));
    if (parts.length >= 2) {
      return (parts.sublist(1).join(' - ').trim(), parts.first.trim());
    }
    return (clean.isEmpty ? 'Local Audio' : clean, 'Local Artist');
  }
}
