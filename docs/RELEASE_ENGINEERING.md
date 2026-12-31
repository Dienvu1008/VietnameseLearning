# Release engineering

Nothing has been published. No store account, signing key or release exists. This document describes what the repository is ready for and what the owner must supply.

## Identifiers and version

| Item | Value | Notes |
|---|---|---|
| Android application id | `vn.dienvu.vietnamese_learning` | Permanent once published to Google Play. Confirm it before the first upload. |
| Windows company and product name | `vn.dienvu` and `vietnamese_learning` in `windows/runner/Runner.rc` | Shown in file properties. Replace with the final publisher and product names. |
| Display name | "Học Tiếng Việt" | Android label. |
| Version | `pubspec.yaml`: `MAJOR.MINOR.PATCH+BUILD` | Current: `0.1.0+1`. The part after `+` is the Android `versionCode`. It must increase on every store upload. |

`dart run tools/check_release_version.dart [--tag vX.Y.Z]` checks the format and that a tag equals `v` plus the version. The release workflow runs it first.

To release: change the version in `pubspec.yaml`, merge to `main`, wait for CI to be green on that commit, tag `vX.Y.Z` on it, push the tag. The tag push builds the artifacts and creates a draft GitHub release. A person reviews the draft and publishes it. Nothing uploads to a store.

## Android

### Signing

`android/app/build.gradle.kts` reads `android/key.properties` (template: `android/key.properties.example`). The file and any `*.jks` or `*.keystore` are git-ignored, and `tools/check_hygiene.dart` fails if one is tracked or appears in history.

- With `key.properties`: the release build is signed with that key.
- Without it: the release build is signed with the debug key and Gradle prints a warning. Such a build installs for testing but cannot be uploaded to Google Play.

Owner steps:
1. Create an upload keystore: `keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`. Store it and its passwords in a password manager, with a backup. Losing it is recoverable on Play only through Google's upload-key reset.
2. Enrol in Play App Signing (the default for new apps) so Google holds the app signing key.
3. For CI releases, add four repository secrets: `ANDROID_KEYSTORE_BASE64` (base64 of the keystore file), `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. The workflow writes them to a temporary `key.properties`, builds, and deletes the files in an `always()` step. A tagged release fails if a secret is missing.

### R8 shrinking

Release builds now run R8 with resource shrinking (`isMinifyEnabled`, `isShrinkResources`). A release APK built with it installed on an Android 14 x86_64 emulator and stayed running for 20 s with no fatal exception in the log. That is a launch check only. The microphone, text to speech and audio playback paths were not exercised in the minified build. If a release build crashes, add a keep rule to `android/app/proguard-rules.pro` with a comment saying which class and why.

The size stayed about 59 MB, because it is mostly native libraries and assets, not Dart or Java code.

The Gradle heap was lowered from 8 GB to 3 GB (`android/gradle.properties`). With 8 GB the Gradle daemon was killed by the operating system on a 16 GB development machine that was also running an emulator. R8 needed no more than 3 GB for this app.

### Other items

- Target SDK: follows the Flutter SDK (`flutter.targetSdkVersion`). Check Google Play's current minimum target API at submission.
- Permissions: `RECORD_AUDIO` only in the release manifest. `INTERNET` is only in debug and profile manifests.
- Bundle: use `flutter build appbundle --release` for Play. The APK is for testing and side-loading.
- Icon and splash: the launcher icons are the Flutter defaults and the splash is the default. Replace them with an original design before publishing. No icon asset is in the repository because the choice is a design decision for the owner. Do not use third-party artwork without a licence.
- Store listing text, screenshots, content rating, data safety form: owner. See `STORE_COMPLIANCE_CHECKLISTS.md`.

## Windows

The release workflow builds `flutter build windows --release` and zips the `Release` folder. The zip is unsigned. Windows SmartScreen will warn users about an unsigned executable.

### MSIX evaluation (not implemented)

Options for the Microsoft Store:

| Option | Pros | Cons |
|---|---|---|
| `msix` pub package (dev dependency) | One command creates the package from the Flutter build, supports Store identity and capabilities | Adds a dev dependency to maintain and to licence-audit. Needs the Partner Center identity values |
| Hand-written package layout and `makeappx` | No new dependency | More manual work and more to get wrong |
| Zip only | Already works | Not Store-ready, no auto-update, SmartScreen warnings |

Recommendation: decide after the owner opens a Partner Center account, because the package identity name, publisher id and publisher display name come from there and cannot be invented. Then add the `msix` package in a small pull request, declare only the `microphone` capability, and build the package in CI as an artifact. For direct (non-Store) distribution a code-signing certificate is needed. The Store signs packages it distributes.

Not done and not verifiable here: installing an MSIX, upgrade behaviour, where Windows stores the app data and whether uninstall removes recordings.

## Workflow `release.yml`

- Trigger: tag `v*`, or manual dispatch. Manual dispatch has a `dry_run` input that defaults to true.
- Jobs: `validate` (version, hygiene), `test` (licence audit, analyze, all tests), `android` (AAB and APK), `windows` (zip), `draft-release` (tags only, creates a draft).
- Dry run: no key secrets are read, the Android artifact is named `android-DRYRUN-debug-signed`, no release is created.
- Permissions: read-only everywhere except `draft-release`, which has `contents: write`.
- A manual dry run on `main` commit 8f5f6e1 succeeded (run 52918233243: validate, test, android, windows; draft-release skipped). That run used the debug key and so exercised neither the secrets path nor the draft-release job. Both are untested until the first real tag. Repeat a dry run before tagging.

## Checks before a release

1. CI green on the exact commit being tagged (not an older run).
2. `docs/RELEASE_READINESS.md` reviewed. The blockers listed there are resolved or accepted by the owner.
3. Android and Windows manual checklist in `PLATFORM_VERIFICATION.md` done on real devices.
4. Privacy policy reviewed and hosted. Store forms filled in.
5. Educator review state of the content matches what the listing says.
