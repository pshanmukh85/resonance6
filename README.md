# Resonance — Flutter Android Music Streaming App

Complete Spotify-style dark music streaming app targeting Android (`minSdk 24`, `targetSdk 34`).

## Features
- Ad-free audio-only streaming via `youtube_explode_dart` with configurable Piped API fallback.
- Local MP3, FLAC, and M4A file scanning and playback.
- Gapless background playback and lock-screen/notification controls via `just_audio` + `audio_service`.
- Hive local database for playlists, liked songs, listening history, search history, and metadata cache.
- Synced karaoke-style and plain lyrics powered by `lrclib.net`.
- Offline downloads manager with per-track deletion and storage usage readout.
- Dynamic album-art color extraction on the Now Playing screen.

## Build Release APK in the Cloud (No Flutter Installed on PC)
This ZIP already includes `.github/workflows/build-apk.yml`:
1. Create a new repository on [github.com](https://github.com/new) and upload the unzipped files.
2. Open the repository's **Actions** tab and click **Build Resonance Android APK** → **Run workflow**.
3. Wait ~3 minutes, then download the **resonance-release-apk** artifact containing `app-release.apk`.

## Build Release APK (macOS / Linux)
```bash
flutter create --org com.resonance --platforms android .
flutter pub get
flutter analyze
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`

## Build Release APK (Windows PowerShell)
```powershell
flutter create --org com.resonance --platforms android .
flutter pub get
flutter analyze
flutter build apk --release
```
Output APK: `build\app\outputs\flutter-apk\app-release.apk`
