# Build, run and install

## Requirements

| Tool | Version used | Notes |
|---|---|---|
| Flutter | 3.47.2 (Dart 3.13.2) | CI pins the same version. Newer Flutter releases deprecate `package:flutter/material.dart`, so upgrade deliberately |
| Windows build | Visual Studio 2022 or later with "Desktop development with C++" | `flutter doctor` must show no issues |
| Android build | Android SDK (platform 36), JDK 17 | `flutter doctor` must show no issues |
| Git | any | The app depends on `Dienvu1008/Sketch` by pinned commit, so `flutter pub get` needs network access once |

## First run

```powershell
git clone https://github.com/Dienvu1008/VietnameseLearning.git
cd VietnameseLearning
flutter pub get
flutter run -d windows
```

On Android, connect a device with USB debugging (or start an emulator) and run `flutter run -d <device-id>`.

## Checks

```powershell
powershell -File tools/check_all.ps1          # packages, content validation, app format/analyze/test
flutter test integration_test/app_test.dart -d windows
flutter test integration_test/performance_test.dart -d windows
```

## Release builds

```powershell
flutter build windows --release     # build/windows/x64/runner/Release/ (zip the whole folder)
flutter build apk --release         # build/app/outputs/flutter-apk/app-release.apk
```

Android release builds are currently **signed with the debug key**, so the APK can be sideloaded for testing but not published to a store. To publish: create an upload keystore, reference it from `android/key.properties` (git-ignored) and change `signingConfig` in `android/app/build.gradle.kts`.

`android/gradle.properties` sets `kotlin.incremental=false`. Without it the Kotlin compiler fails when the project (D:) and the pub cache (C:) are on different drives.

## Installing a Windows build

1. Copy the whole `Release` folder (the `.exe` needs the DLLs and `data` folder next to it).
2. Run `vietnamese_learning.exe`. No installer or administrator rights are needed.
3. Data is stored in the user's Documents folder (`vietnamese_learning.sqlite`) and recordings under `Documents/recordings/`. Deleting the app does not delete them. Use the parent area ("Xóa dữ liệu của bé") or delete those files.

## Installing on Android

`adb install -r build/app/outputs/flutter-apk/app-release.apk`, or copy the APK to the device and open it. The first recording asks for the microphone permission. Uninstalling the app removes its data (backups are disabled).

## Regenerating database code

After editing `lib/data/app_database.dart`:

```powershell
dart run build_runner build
dart format lib/data
```

CI fails if the committed generated file differs.

## Adding or changing content

See `docs/CONTENT_PACK_FORMAT.md`. After editing assets run `dart run learning_core:update_checksums <pack>` and `dart run learning_core:validate_content <pack>` from `packages/learning_core`. Packs bundled in the app are listed under `flutter: assets:` in `pubspec.yaml` and loaded in `lib/app/bootstrap.dart`.
