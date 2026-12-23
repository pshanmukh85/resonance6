# Resonance — Claude Code Build Instructions

This folder contains the complete Flutter Android music streaming app **Resonance** (`com.resonance.music`).

## Goal
Generate the missing Android Gradle wrapper/platform scaffolding, resolve any Flutter/AGP version differences on the local machine, verify the app compiles cleanly, and build a release APK at:

```
build/app/outputs/flutter-apk/app-release.apk
```

## Required Android Configuration (Do Not Lose These!)
- Package / Application ID / Namespace: `com.resonance.music`
- `minSdk = 24`, `targetSdk = 34`, `multiDexEnabled = true`
- Java / Kotlin target: **17**
- Extra dependency in app gradle file: `androidx.media:media:1.7.0`
- `android/app/src/main/AndroidManifest.xml` must preserve:
  - Permissions: `INTERNET`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `POST_NOTIFICATIONS`, `READ_MEDIA_AUDIO`, `READ_EXTERNAL_STORAGE` (`maxSdkVersion="32"`)
  - `com.ryanheise.audioservice.AudioService` (`foregroundServiceType="mediaPlayback"`)
  - `com.ryanheise.audioservice.MediaButtonReceiver`
- `android/app/src/main/kotlin/com/resonance/music/MainActivity.kt` must extend `AudioServiceActivity`

## Step-by-Step Build Steps
1. Back up `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/com/resonance/music/MainActivity.kt`, and the existing `android/*.gradle` files.
2. Run `flutter create --org com.resonance --project-name resonance_music --platforms android .` to generate the Gradle wrapper, launcher icons, and resources.
3. Delete the template `test/widget_test.dart` (it references `MyApp`, which does not exist here) and remove any duplicate template `MainActivity.kt` under `resonance_music/`.
4. Restore `AndroidManifest.xml` and `com/resonance/music/MainActivity.kt`.
5. **Gradle config by Flutter version:**
   - **Flutter 3.24–3.35 (Groovy):** Restore the included `android/settings.gradle`, `android/build.gradle`, and `android/app/build.gradle` (and remove any generated `.kts` files).
   - **Flutter 3.38+ / 3.50+ (Kotlin DSL):** Keep the newly generated `android/settings.gradle.kts`, `android/build.gradle.kts`, and `android/gradle/wrapper/gradle-wrapper.properties`. Update `android/app/build.gradle.kts` with `namespace = "com.resonance.music"`, `applicationId = "com.resonance.music"`, `minSdk = 24`, `targetSdk = 34`, `compileSdk = flutter.compileSdkVersion`, `multiDexEnabled = true`, `signingConfig = signingConfigs.getByName("debug")` for release (unless `key.properties` is present), and `implementation("androidx.media:media:1.7.0")`.
6. Run `flutter pub get`.
7. Run `flutter analyze` (note: deprecation info messages on `package:flutter/material.dart` or `onReorder` in newer Flutter 3.41+ are harmless and do not block release builds).
8. Run `flutter build apk --release`.
9. Confirm `build/app/outputs/flutter-apk/app-release.apk` exists and report its size.

## Project Structure
- `lib/main.dart` — App entry point, Hive initialization, AudioService init, providers
- `lib/theme/app_themes.dart` — All 8 Resonance theme worlds (Prism, Spider-Man, Batman, Dune, Valorant, Doomsday, Cyberpunk, Ghibli)
- `lib/models/` — `track.dart`, `playlist.dart`, `lyric_line.dart`
- `lib/services/` — `storage_service.dart`, `music_service.dart` (Saavn + Audius + Piped fallback), `local_audio_service.dart`, `lyrics_service.dart`, `download_service.dart`, `audio_handler.dart`
- `lib/providers/` — `theme_provider.dart`, `player_provider.dart`, `library_provider.dart`
- `lib/screens/` — `main_shell.dart`, `home_screen.dart`, `search_screen.dart`, `library_screen.dart`, `playlist_detail_screen.dart`, `downloads_screen.dart`, `now_playing_screen.dart`
- `lib/widgets/` — `theme_backdrop.dart`, `theme_picker_sheet.dart`, `mini_player.dart`, `track_tile.dart`, `lyrics_view.dart`, `queue_sheet.dart`, `track_options_sheet.dart`
