class LyricLine {
  final Duration timestamp;
  final String text;

  const LyricLine({
    required this.timestamp,
    required this.text,
  });
}

class LyricsResult {
  final bool found;
  final bool instrumental;
  final List<LyricLine> syncedLines;
  final String? plainLyrics;

  const LyricsResult({
    required this.found,
    this.instrumental = false,
    this.syncedLines = const [],
    this.plainLyrics,
  });

  bool get hasSynced => syncedLines.isNotEmpty;
}
