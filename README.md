# Vietnamese Learning

An offline-first Flutter app that helps children learn Vietnamese literacy: letters and sounds, syllables and tones, spelling, reading and writing. It targets children preparing for Grade 1 (**Pre-school mode**) and children in Grade 1 (**Grade 1 mode**), on **Android** and **Windows**.

> Status: MVP 0.1.0, ready for owner review. Windows is built and tested; Android builds but has never been run on a device. See [PROJECT_STATUS.md](PROJECT_STATUS.md), [RELEASE_READINESS.md](RELEASE_READINESS.md) and [RISK_REGISTER.md](RISK_REGISTER.md).

## What it does

- A Vietnamese syllable engine that separates **orthography** (initial, medial, nucleus, final, tone), **teaching sequence** and **presentation**.
- Content-driven spelling animations (`con cá` → `c`, `on`, `con`, `c`, `á`, `cá`, `con cá`) built from data, with replay, pause, speed control and audio markers.
- Exercises: multiple choice, matching, syllable ordering, missing letter, word completion, typing, handwriting.
- Reading activities with recording, playback and provider-independent speech recognition.
- Local progress with a configurable mastery model (completing a lesson is not mastery).
- Content packs with a versioned manifest, checksums and license metadata, plus a validator that runs locally and in CI.

## Important content notice

The bundled content pack (`content/packs/demo_original`) is **original development material**. It is not a published textbook, does not follow any textbook's method, and ships **without human-recorded pronunciation**. An authorised textbook pack can be added later without changing the engines. See [docs/CONTENT_PACK_FORMAT.md](docs/CONTENT_PACK_FORMAT.md).

## Repository layout

| Path | Purpose |
|---|---|
| `lib/` | Flutter app (UI, platform adapters, storage) |
| `packages/phonics_engine` | Pure Dart. Vietnamese Unicode, tones, syllable structure, word spans |
| `packages/learning_core` | Pure Dart. Content packs, validator, timelines, exercises, progress, mastery, reading assessment, platform ports |
| `content/packs/` | Content packs (original demo pack) |
| `tools/` | Developer scripts |
| `docs/` | Architecture decisions, formats, privacy, test strategy |

## Build and run

Requirements: Flutter 3.47+ (Dart 3.13+). For Android: Android SDK. For Windows: Visual Studio with "Desktop development with C++".

```powershell
flutter pub get
flutter run -d windows        # or an Android device/emulator
```

Full instructions: [docs/BUILD_AND_INSTALL.md](docs/BUILD_AND_INSTALL.md). Run the checks (same as CI):

```powershell
powershell -File tools/check_all.ps1
```

Validate a content pack:

```powershell
cd packages/learning_core
dart run learning_core:validate_content ../../content/packs/demo_original
```

More: [ARCHITECTURE.md](ARCHITECTURE.md), [ROADMAP.md](ROADMAP.md), [docs/TESTING.md](docs/TESTING.md), [docs/CODING_STANDARDS.md](docs/CODING_STANDARDS.md), [docs/PRIVACY.md](docs/PRIVACY.md).

## License

Application code: Apache-2.0 (see `LICENSE`). Original demo content: CC0-1.0. Third-party packages keep their own licenses (see `docs/LICENSES.md`).
