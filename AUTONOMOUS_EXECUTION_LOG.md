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
