# DriveOS
A lightweight, dark, Android Auto-inspired dashboard and simulator built with Flutter. Includes configurable app shortcuts and a native Android package-launch bridge.

## Current implementation
- Responsive phone / head-unit / desktop layout
- Dark dashboard with subtle translucent glass panels (no heavy blur)
- Drive mode and simulator mode toggle
- Add and remove app shortcuts; saved locally with SharedPreferences
- Android package launch via a Kotlin MethodChannel
- Windows build target via Flutter

## Build prerequisites
Install Flutter stable, Android Studio + Android SDK (for APK), and Visual Studio 2022 with **Desktop development with C++** (for Windows EXE). Run `flutter doctor` first.

## Build
```bash
flutter pub get
flutter run -d chrome                 # browser preview (requires Chrome)
flutter build apk --release           # Android APK
flutter build windows --release       # Windows EXE folder
```
The Windows output is in `build/windows/x64/runner/Release/`. Zip that folder to distribute the EXE with its required DLLs/data folder; do not copy the EXE alone.

## Android shortcut setup
Use the app's **Add app** button and enter the Android package ID. Example: Spotify `com.spotify.music`; Google Maps `com.google.android.apps.maps`. Long-press a tile to remove it. Android package visibility / launch behavior can vary by OS version and app policy.

## Important scope notes
DriveOS is a standalone launcher/dashboard, not a certified Android Auto receiver or Android Auto replacement. It does not project onto a car display through the Android Auto protocol, and it does not embed Spotify. It launches installed apps through Android's normal launch intents. Head-unit compatibility depends on the head unit accepting ordinary Android APKs. Windows is a testing/desktop target; Android package IDs do not launch Android apps on Windows.

## Project layout
- `lib/main.dart` — dashboard, shortcut UI, persistence
- `android/app/src/main/kotlin/.../MainActivity.kt` — Android app launch bridge
- `preview.html` — zero-install browser prototype
