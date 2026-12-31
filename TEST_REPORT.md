# Test report

Environment: Windows 11, Flutter 3.47.2, Dart 3.13.2. Results are from runs on the development machine; CI results are in the GitHub Actions tab.

## Summary

| Suite | Command | Tests | Result |
|---|---|---|---|
| `phonics_engine` unit | `dart test` in `packages/phonics_engine` | 77 | pass |
| `learning_core` unit and content | `dart test` in `packages/learning_core` | 96 | pass |
| App widget, storage and guard tests | `flutter test` | 93 | pass |
| Windows integration | `flutter test integration_test/app_test.dart -d windows` | 2 | pass |
| Windows performance guard | `flutter test integration_test/performance_test.dart -d windows` | 1 | pass (debug build) |
| Content validation | `dart run learning_core:validate_content ../../content/packs/demo_original` | n/a | 0 errors, 2 warnings (no recordings yet) |
| Static analysis | `dart analyze` (packages), `flutter analyze` (app) | n/a | no issues |
| Formatting | `dart format --set-exit-if-changed` | n/a | clean |

Total automated tests: 269 (266 run in the standard check, 3 integration).

## Coverage by area

| Area | Tests | Where |
|---|---|---|
| Unicode normalisation, tones, tone-mark placement, syllable structure, spans, 189-word corpus, invalid syllables | 77 | `phonics_engine/test` |
| Content loading and every validator rule (mutation tests on a copy of the demo pack) | 27 | `learning_core/test/content_test.dart` |
| Timeline builder and controller (ticks, pause, speed, seek, audio sync, markers) | 19 | `learning_core/test/timeline_test.dart` |
| Exercise evaluation (all types), tone feedback, tracing geometry | 18 | `learning_core/test/exercise_test.dart` |
| Progress service, mastery policy, recommendations, events | 20 | `learning_core/test/progress_test.dart` |
| Review planner | 5 | `learning_core/test/review_planner_test.dart` |
| Reading alignment and assessment | 7 | `learning_core/test/reading_test.dart` |
| Drift repositories, restart persistence | 9 | `test/data` |
| Navigation and mode selection | 5 | `test/features/navigation_test.dart` |
| Learn animation: timer, pause, replay, speed, keyboard, syllable tap, audio markers | 14 | `test/features/learn_test.dart` |
| Exercise widgets, keyboard, touch, mouse, stylus, undo/clear | 20 | `test/features/exercises_test.dart` |
| Reading: record, replay, permission denied, device failures, recogniser | 10 | `test/features/reading_test.dart` |
| Lesson flow including a full pre-school lesson and restart | 6 | `test/features/lesson_flow_test.dart` |
| Parent area, gate, recordings, data deletion | 6 | `test/features/parent_test.dart` |
| Review sessions | 3 | `test/features/review_test.dart` |
| Accessibility and font scaling | 10 | `test/features/accessibility_test.dart` |
| Sketch adapter | 6 | `test/handwriting/sketch_ink_surface_test.dart` |
| Offline, privacy and license guards | 4 | `test/quality_guards_test.dart` |
| Real engine, real assets, real SQLite file, restart | 2 | `integration_test/app_test.dart` |

## Platform verification

| Platform | Verification | Evidence |
|---|---|---|
| Windows | Release build succeeds; the executable starts, creates its database and shows the window; integration tests pass on the Windows debug build | `flutter build windows --release` (32 MB folder) |
| Android | Release APK builds (58.8 MB). Merged release manifest requests only `RECORD_AUDIO`. **Never installed or run**: no device or emulator was available | `flutter build apk --release` |

## Not verified (hardware or environment)

- Any Android runtime behaviour: touch, layout on real phones, TalkBack, Android TTS voices, microphone, performance.
- Real microphone recording on Windows (recorder is faked in tests; the `record` plugin was built and linked but not exercised against a microphone).
- Real audio playback of pack assets and device text to speech (faked in tests).
- Physical stylus, pressure and palm rejection, for both the built-in canvas and the Sketch adapter. Only synthetic pointer events were used.
- CodeQL: not applicable, Dart is not a supported CodeQL language.

## Defects found by tests and fixed

| Defect | Found by | Fix |
|---|---|---|
| `ExerciseView` read an inherited widget in `initState` | first widget run | create controller in `didChangeDependencies` |
| Reading screen looked up the app scope in `dispose` (crash when leaving) | reading tests | keep services reference |
| `setState` callbacks returned a Future in the parent area | parent tests | block bodies |
| Home screen crashed after "delete all data" | parent tests | null-safe reload |
| Trace check accepted an "o" for a "c" guide | exercise tests | precision threshold 0.65 to 0.85 |
| Cards unreachable by screen readers; unlabeled 30 dp step dots; overflow at 2x text | accessibility tests | semantics `onTap`, 48 dp labelled dots, `Wrap` rows |
| Finger could not draw in the Sketch adapter | Sketch tests | `touchDrawsWhenNoPen: true` |
| CI used a newer Flutter than local and analyzed packages from the root | first CI run | pin Flutter 3.47.2 and Dart 3.13.2; exclude `packages/**` from the app analysis |
