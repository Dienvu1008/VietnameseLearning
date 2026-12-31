# Platform verification (Phase 10)

Date: 31 Dec 2026. Machine: Windows 11 (build 26300), Flutter 3.47.2. This records what was run and what was not.

## Android

| Check | Result |
|---|---|
| Debug APK build | Passed. |
| Release APK build (earlier, Phase 07) | Passed, 58.8 MB, signed with the debug key (not distributable). |
| Device | One Android emulator: `sdk gphone64 x86_64`, Android 14 (API 34), AVD `plk_test`. It was already running and had not finished booting at first. Installation failed until boot completed. |
| `integration_test/app_test.dart` on the emulator | Passed, 2 of 2 (learn and practise, close and reopen with progress kept; bundled pack loads and validates). |
| `integration_test/performance_test.dart` on the emulator | Failed its raster threshold: bootstrap 1246 ms (limit 3000), 101 frames, build average 12.1 ms, raster average 54.9 ms, p99 595 ms (limit 50 ms average). |
| Physical phone or tablet | Not available. Not tested. |
| Real stylus, touch pressure, palm rejection | Not tested. Only simulated pointer events in widget tests. |
| Microphone recording, Android TTS voices | Not tested on the emulator. Voice availability depends on installed voice data. |
| Different screen sizes, rotation, font scale | Not tested on Android. |

Reading of the performance result: an x86 emulator draws without a physical GPU, so the raster time says little about a phone. The result is a reason to measure on a real mid-range device before release, not a verdict. The threshold was left unchanged.

## Windows

| Check | Result |
|---|---|
| Release build | Passed (also in CI). |
| Launch smoke (`tools/smoke_windows.ps1`) | Passed: the process stayed alive and responsive for 8 s, window title "Học Tiếng Việt", 146 MB working set. The first try found no visible window handle after 30 s; the script then treats that as a warning, because the window stays hidden until the first frame draws and the session may have been locked. A later run showed the title. |
| `integration_test` on Windows | Passed locally in earlier phases and in CI (`integration-windows`). |
| Performance test on Windows | Passed in earlier phases (thresholds met). |
| Clean machine install, uninstall, data folder | Not tested. |
| Touch screen or pen on Windows | Not tested. |
| High DPI, window resizing, keyboard navigation | Not tested. |

## Automated regression tests added

`test/handwriting/canvas_regression_test.dart` runs the same pointer-lifecycle checks against both the built-in canvas and the Sketch canvas: cancelled gesture, second finger ignored, undo and clear on an empty canvas, points clamped to the frame, non-decreasing time stamps. It also checks that a secondary mouse button does not draw and that a tap leaves a dot on the built-in canvas. All 12 pass. These use simulated events and say nothing about real hardware.

## What a person still has to do

1. Run `tools/smoke_windows.ps1` and the manual checklist below on a clean Windows machine.
2. Install the release APK on at least one phone and one tablet. Walk through the checklist.
3. Run the child test plan (`CHILD_USABILITY_TEST_PLAN.md`) with real children and a parent present.

## Manual checklist (each platform)

- First launch shows the splash, then the home screen, offline.
- A lesson plays, the spelling animation runs, pause and resume work.
- A handwriting exercise: finger or pen draws smoothly, undo and clear work, palm resting does not draw (when a pen is present).
- Reading practice: the microphone prompt appears, recording works, playback works, switching to another app cancels the recording.
- With the device's Vietnamese voice removed or absent, the app shows "no sound yet" and does not crash.
- Parent area: arithmetic gate, optional PIN, wrong-PIN lock, deleting a recording, deleting a learner.
- Kill the app mid-lesson, reopen: progress is kept.
- Rotate (Android), resize (Windows), set the largest font size: nothing is cut off.
