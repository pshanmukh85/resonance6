import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'providers/library_provider.dart';
import 'providers/player_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_shell.dart';
import 'services/audio_handler.dart';
import 'services/download_service.dart';
import 'services/music_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = StorageService();
  await storage.init();

  final musicService = MusicService(storage);
  final downloadService = DownloadService(storage, musicService);
  final audioHandler = await AudioService.init(
    builder: () => ResonanceAudioHandler(
      storage: storage,
      downloadService: downloadService,
      musicService: musicService,
    ),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.resonance.music.playback',
      androidNotificationChannelName: 'Resonance Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      androidNotificationIcon: 'mipmap/ic_launcher',
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        Provider<MusicService>.value(value: musicService),
        Provider<DownloadService>.value(value: downloadService),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(storage),
        ),
        ChangeNotifierProvider(
          create: (_) => LibraryProvider(storage, downloadService)..loadAll(),
        ),
        ChangeNotifierProvider(
          create: (_) => PlayerProvider(audioHandler, storage),
        ),
      ],
      child: const ResonanceApp(),
    ),
  );
}

class ResonanceApp extends StatelessWidget {
  const ResonanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    final activeTheme = context.watch<ThemeProvider>().current;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: activeTheme.bgBase,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    return MaterialApp(
      title: 'Resonance',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: activeTheme.bgBase,
        colorScheme: ColorScheme.dark(
          primary: activeTheme.accent,
          secondary: activeTheme.accent2,
          surface: activeTheme.bgSurface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: activeTheme.bgBase,
          contentTextStyle: const TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
        ),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}
