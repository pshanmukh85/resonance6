enum TrackSource { stream, piped, local }

class Track {
  final String id;
  final String title;
  final String artist;
  final String album;
  final Duration duration;
  final String artworkUrl;
  final TrackSource source;
  final String? localPath;
  final String? streamUrl;
  final String? genre;
  final String? year;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.artworkUrl,
    required this.source,
    this.localPath,
    this.streamUrl,
    this.genre,
    this.year,
  });

  Track copyWith({
    String? title,
    String? artist,
    String? album,
    Duration? duration,
    String? artworkUrl,
    TrackSource? source,
    String? localPath,
    String? streamUrl,
    String? genre,
    String? year,
  }) {
    return Track(
      id: id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      duration: duration ?? this.duration,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      source: source ?? this.source,
      localPath: localPath ?? this.localPath,
      streamUrl: streamUrl ?? this.streamUrl,
      genre: genre ?? this.genre,
      year: year ?? this.year,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'durationMs': duration.inMilliseconds,
        'artworkUrl': artworkUrl,
        'source': source.name,
        'localPath': localPath,
        'streamUrl': streamUrl,
        'genre': genre,
        'year': year,
      };

  factory Track.fromMap(Map<dynamic, dynamic> map) {
    final sourceStr = map['source']?.toString() ?? 'stream';
    return Track(
      id: map['id'].toString(),
      title: map['title']?.toString() ?? 'Unknown Title',
      artist: map['artist']?.toString() ?? 'Unknown Artist',
      album: map['album']?.toString() ?? 'Single',
      duration: Duration(milliseconds: (map['durationMs'] as num?)?.toInt() ?? 0),
      artworkUrl: map['artworkUrl']?.toString() ?? '',
      source: TrackSource.values.firstWhere(
        (s) => s.name == sourceStr,
        orElse: () => TrackSource.stream,
      ),
      localPath: map['localPath']?.toString(),
      streamUrl: map['streamUrl']?.toString(),
      genre: map['genre']?.toString(),
      year: map['year']?.toString(),
    );
  }
}
