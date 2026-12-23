import 'package:flutter/material.dart';

class AppThemeData {
  final String id;
  final String name;
  final String subtitle;
  final String worldLabel;
  final Color bgBase;
  final Color bgSurface;
  final Color accent;
  final Color accent2;
  final Color accent3;
  final Color accentFg;
  final Color borderGlow;
  final List<Color> gradientColors;
  final String searchPlaceholder;
  final String actionLabel;

  const AppThemeData({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.worldLabel,
    required this.bgBase,
    required this.bgSurface,
    required this.accent,
    required this.accent2,
    required this.accent3,
    required this.accentFg,
    required this.borderGlow,
    required this.gradientColors,
    required this.searchPlaceholder,
    required this.actionLabel,
  });
}

class AppThemes {
  static const List<AppThemeData> all = [
    AppThemeData(
      id: 'prism',
      name: 'Prism',
      subtitle: 'Quiet violet light & soft prism beam',
      worldLabel: 'Refraction Field',
      bgBase: Color(0xFF110D1F),
      bgSurface: Color(0xB81B1433),
      accent: Color(0xFFFF5E7E),
      accent2: Color(0xFF63D2FF),
      accent3: Color(0xFFFFB84D),
      accentFg: Color(0xFF0E0A16),
      borderGlow: Color(0x73FF5E7E),
      gradientColors: [Color(0xFF251340), Color(0xFF5B1D4E), Color(0xFF112D4E)],
      searchPlaceholder: 'Search songs, artists, or albums...',
      actionLabel: 'Go',
    ),
    AppThemeData(
      id: 'spiderman',
      name: 'Spider-Man',
      subtitle: 'Midnight sky, crimson mist & silk web',
      worldLabel: 'Silk Horizon',
      bgBase: Color(0xFF070C1B),
      bgSurface: Color(0xBF0E162B),
      accent: Color(0xFFFF2B4A),
      accent2: Color(0xFF3385FF),
      accent3: Color(0xFFFF6B81),
      accentFg: Color(0xFFFFFFFF),
      borderGlow: Color(0x8CFF2B4A),
      gradientColors: [Color(0xFF4B0C19), Color(0xFF101D47), Color(0xFF070C1B)],
      searchPlaceholder: 'Web-search songs, artists, or playlists...',
      actionLabel: 'Thwip',
    ),
    AppThemeData(
      id: 'batman',
      name: 'Batman',
      subtitle: 'Obsidian fog & single golden beam',
      worldLabel: 'Night Signal',
      bgBase: Color(0xFF090B10),
      bgSurface: Color(0xCC13161F),
      accent: Color(0xFFF5C518),
      accent2: Color(0xFF7E97BF),
      accent3: Color(0xFFE8A800),
      accentFg: Color(0xFF0B0C10),
      borderGlow: Color(0x85F5C518),
      gradientColors: [Color(0xFF1B1F29), Color(0xFF2D2612), Color(0xFF090B10)],
      searchPlaceholder: 'Scan the Batcomputer for tracks...',
      actionLabel: 'Track',
    ),
    AppThemeData(
      id: 'dune',
      name: 'Dune',
      subtitle: 'Sweeping dune & warm spice twilight',
      worldLabel: 'Deep Desert',
      bgBase: Color(0xFF160E09),
      bgSurface: Color(0xC2241710),
      accent: Color(0xFFEE7C2E),
      accent2: Color(0xFFF2C36B),
      accent3: Color(0xFF3CA3FF),
      accentFg: Color(0xFF140B05),
      borderGlow: Color(0x85F2C36B),
      gradientColors: [Color(0xFF59260F), Color(0xFF3A2312), Color(0xFF160E09)],
      searchPlaceholder: 'Seek songs across the dunes...',
      actionLabel: 'Seek',
    ),
    AppThemeData(
      id: 'valorant',
      name: 'Valorant',
      subtitle: 'Matte slate wall & sharp coral light',
      worldLabel: 'Protocol Grid',
      bgBase: Color(0xFF0F1923),
      bgSurface: Color(0xC7162432),
      accent: Color(0xFFFF4655),
      accent2: Color(0xFF00E5C3),
      accent3: Color(0xFFECE8E1),
      accentFg: Color(0xFFFFFFFF),
      borderGlow: Color(0x8CFF4655),
      gradientColors: [Color(0xFF3F1821), Color(0xFF0F1923), Color(0xFF0C2E33)],
      searchPlaceholder: 'Lock target: track, artist, or album...',
      actionLabel: 'Lock',
    ),
    AppThemeData(
      id: 'doomsday',
      name: 'Doomsday',
      subtitle: 'Obsidian horizon & emerald aurora',
      worldLabel: 'Latverian Rift',
      bgBase: Color(0xFF060C09),
      bgSurface: Color(0xC70C1712),
      accent: Color(0xFF22E58B),
      accent2: Color(0xFFF5A623),
      accent3: Color(0xFF6CF0B3),
      accentFg: Color(0xFF05140D),
      borderGlow: Color(0x8F22E58B),
      gradientColors: [Color(0xFF07291C), Color(0xFF101714), Color(0xFF302008)],
      searchPlaceholder: 'Summon tracks, artists, or realms...',
      actionLabel: 'Invoke',
    ),
    AppThemeData(
      id: 'cyberpunk',
      name: 'Cyberpunk',
      subtitle: 'Calm rainy glass & neon bokeh',
      worldLabel: 'Neon Rain',
      bgBase: Color(0xFF0C0818),
      bgSurface: Color(0xC4160F2A),
      accent: Color(0xFFFF3DF0),
      accent2: Color(0xFF00F0FF),
      accent3: Color(0xFFFFE14D),
      accentFg: Color(0xFF0E0717),
      borderGlow: Color(0x8C00F0FF),
      gradientColors: [Color(0xFF43104C), Color(0xFF102A46), Color(0xFF170D2E)],
      searchPlaceholder: 'Ping the net for tracks or artists...',
      actionLabel: 'Ping',
    ),
    AppThemeData(
      id: 'ghibli',
      name: 'Ghibli',
      subtitle: 'Misty pine ridges & warm pale dusk',
      worldLabel: 'Cedar Meadow',
      bgBase: Color(0xFF0D1A17),
      bgSurface: Color(0xC4132622),
      accent: Color(0xFF5AD4A4),
      accent2: Color(0xFFF4C96B),
      accent3: Color(0xFF73C2FB),
      accentFg: Color(0xFF091512),
      borderGlow: Color(0x805AD4A4),
      gradientColors: [Color(0xFF173F33), Color(0xFF244557), Color(0xFF2F331C)],
      searchPlaceholder: 'Wander through songs or artists...',
      actionLabel: 'Find',
    ),
  ];

  static AppThemeData byId(String? id) {
    if (id == null) return all.first;
    return all.firstWhere((t) => t.id == id, orElse: () => all.first);
  }
}
