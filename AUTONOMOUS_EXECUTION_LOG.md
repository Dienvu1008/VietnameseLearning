# Autonomous execution log

Commit hashes are in `git log`; the main ones are listed per phase. Test counts are in TEST_REPORT.md.

## Phase 00 - Repository investigation and architecture

- **Environment.** Flutter 3.47.2, Dart 3.13.2, Android SDK 36, Visual Studio 2026, `flutter doctor` clean. Devices: Windows desktop only. No Android device or emulator.
- **GitHub.** `gh` authenticated as Dienvu1008. No `VietnameseLearning` repository existed and the workspace folder was empty, so the repository was created (public) from that folder.
- **Sketch** (`D:\Workspace\Sketch`, commit acf2472, clean, `main` = `origin/main`) read without changes. Its S5-0 contract requires git dependencies pinned to a commit.
- **Documents.** README, ARCHITECTURE, ROADMAP, DECISIONS and ADRs 0001-0009, RISK_REGISTER, PROJECT_STATUS, docs/ (format, testing, coding standards, privacy).
- **Commit** `3cce4c6`: docs, `phonics_engine`, `learning_core`, demo pack.
- **Decision.** Engines were written before the UI because the UI depends on them.

## Phase 01 - Learning foundation, with Phases 02-05 in the same app commit

- Drift/SQLite repositories (attempts append-only), mode selection, lesson map, lesson player, parent area, audio and recorder and TTS ports with plugin implementations, Android manifest, Windows title.
- **Commit** `a009fbb`. 70 app tests and 2 Windows integration tests at that point.
- Problems solved: Kotlin incremental cache failure across drives (`kotlin.incremental=false`); widget lifecycle bugs found by tests (inherited lookup in `initState` and `dispose`, `setState` returning a Future).

## Phase 02 - Phonics and interactive animation

- Engine finished first (`phonics_engine`, timeline, controller). UI: `SequencePlayer`, `AnimatedWord`, step dots, speed, keyboard, syllable tap, audio-marker path. 14 widget tests, 19 timeline tests.
- Limitation recorded: no recorded audio exists, so marker synchronisation is tested with synthetic markers only.

## Phase 03 - Handwriting and exercises

- All six exercise UIs, answer checking, built-in ink canvas, trace check, Sketch adapter behind `InkSurface` with pinned git dependency. The Sketch adapter first drew nothing for touch because Sketch's arbitration treats a finger as pan; fixed with `touchDrawsWhenNoPen`.
- The trace check first accepted an "o" for a "c" guide; precision threshold raised.

## Phase 04 - Reading and speech

- `ReadingView` with permission denial, no device, platform error and unsupported paths; newest-recording-only retention; skip does not record an attempt; optional recogniser.

## Phase 05 - Adaptive learning

- `planReview` and a review session reachable from the home banner. Parent summary separates completed lessons from mastered skills.

## Phase 06 - Quality and release preparation

- Accessibility tests found five real defects (listed in TEST_REPORT.md); all fixed.
- Offline, privacy and license guard tests; license audit (`docs/LICENSES.md`); security review; performance notes; build and install guide.
- Windows release: built, started, database created. Android release APK built (58.8 MB). Neither was run on a device.
- First CI runs failed because CI used Flutter 3.50.4 (deprecated `material.dart`) and the root analysis included the packages. CI now pins Flutter 3.47.2 and Dart 3.13.2.
- Dependabot opened pull requests; they were not merged (major bumps need review).

# Second mission (0.1.0 to 0.2.x)

## Phase 07 - Stabilization
- Restructured CI around a `changes` job and one gate job `ci-ok`. Merged Dependabot work as one change (Gradle 9.9.4, AGP 9.5.3, Kotlin 2.5.0, lints 6.1.0, actions bumps) and closed the separate PRs. Added optional parent PIN, lifecycle handling and a start-up splash. The first PR run failed on the licence check (it read a cache path that differs on GitHub runners); fixed by reading sources from `pubspec.lock`.

## Phase 08 - Educational foundation
- Official sources could not be retrieved as text; recorded as identified, not read. Built a curriculum model, review states and a coverage report. Fourth demo lesson added. ADRs 0010 to 0013.

## Phase 09 - Audio
- Added audio metadata, WAV analysis and QA rules. Found that the computer-voice label appeared even with no Vietnamese voice; fixed.

## Phase 10 - Verification and privacy
- The Android emulator was running but unfinished booting at first; installs failed with a package-service error until boot completed. Later the system service restarted once under memory pressure. Integration tests passed on API 34. The performance test failed its raster threshold on the emulator; the threshold was not changed.
- Windows smoke script: the first run reported no window handle (hidden until first frame); the script now warns instead of failing on that.
- Added 12 canvas regression tests; all passed on the first run. Privacy documents and store checklists written from the code.

## Phase 11 - Release engineering
- Enabling R8 made the Gradle daemon crash (out of memory on a 16 GB machine with an emulator running). Lowered the Gradle heap to 3 GB; the build then passed. The minified APK starts on the emulator.
- Release workflow and version check written. The workflow has not been run.