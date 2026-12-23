class Playlist {
  final String id;
  final String name;
  final String description;
  final List<String> trackIds;
  final int createdAtMs;

  const Playlist({
    required this.id,
    required this.name,
    this.description = '',
    this.trackIds = const [],
    required this.createdAtMs,
  });

  Playlist copyWith({
    String? name,
    String? description,
    List<String>? trackIds,
  }) {
    return Playlist(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      trackIds: trackIds ?? this.trackIds,
      createdAtMs: createdAtMs,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'trackIds': trackIds,
        'createdAtMs': createdAtMs,
      };

  factory Playlist.fromMap(Map<dynamic, dynamic> map) {
    return Playlist(
      id: map['id'].toString(),
      name: map['name']?.toString() ?? 'Untitled Playlist',
      description: map['description']?.toString() ?? '',
      trackIds: List<String>.from(map['trackIds'] ?? const []),
      createdAtMs: (map['createdAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}
