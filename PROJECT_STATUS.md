# Project status

Version 0.1.0 (pubspec), with the 0.2.x work (Phases 07 to 11) on `main` or in open pull requests. Levels: **I** implemented, **U** unit tested, **W** widget tested, **G** integration tested, **P** platform verified (built and started), **H** hardware verified (real device).

Nothing in this project is hardware verified. Nothing has been reviewed by an educator or a lawyer. Nothing has been published.

| Area | Level | Notes |
|---|---|---|
| `phonics_engine` | I U | 81 tests, 189-word corpus. `pedagogy.dart` flags which words depend on teaching rules that need educator review. Rhyme inventory is permissive, not official (R-01) |
| Content pack model, loader, validator, CLIs | I U G | Mutation tests per rule. Audio metadata and technical audio checks added in Phase 09 |
| Curriculum model, outcomes, coverage report | I U | Phase 08. Project-authored outcomes, not the official text (R-14). `docs/COVERAGE_REPORT.md` is generated |
| Review states | I U | `educator_review_required` for the demo pack. No state above `draft` or `educator_review_required` has been earned |
| Demo content pack | I | Original, CC0, 4 lessons, 34 items, both modes. No human audio (R-03) |
| Timeline, spelling animation, exercises, reading | I U W | As in the MVP |
| Handwriting, built-in and Sketch | I U W | Phase 10 added 12 pointer-lifecycle regression tests across both. Simulated pointers only |
| Audio playback, computer voice fallback | I W | A missing Vietnamese voice is now reported as "no sound yet" instead of a false "computer voice" label |
| Audio QA (WAV analysis, metadata rules) | I U | Checks levels, clipping, silence, length, sample rate. Cannot judge speech content |
| Recording, playback, deletion | I W | Recording is cancelled and deleted on pause. Microphone not exercised on hardware |
| Progress storage (Drift) | I U G | Restart persistence verified on Windows and on an Android emulator |
| Parent area, optional PIN | I U W | PBKDF2 hash with lockout (ADR-0013). Arithmetic gate remains. Neither is strong security |
| Start-up | I W | Splash on first frame, bootstrap retry on failure |
| CI | I G | One gate job `ci-ok`, path filters, platform builds on pull requests, nightly run. `main` branch protection is not enabled (owner) |
| Windows release build and launch smoke | P | `tools/smoke_windows.ps1` passed once locally |
| Android debug build and integration tests | P G | 2 integration tests passed on an Android 14 x86_64 emulator |
| Android release build (R8, minified) | P | Built, installed and started on the emulator for 20 s with no fatal log entry. Debug-signed. Microphone, TTS and playback paths not exercised in it |
| Android performance on the emulator | P | Raster average 55 ms against a 50 ms test threshold. An emulator is not representative. Needs a real device |
| Release workflow | I G | One manual dry run succeeded on 8f5f6e1 (run 52918233243). Secrets path and draft release never executed |
| Privacy documents | I | Inventory, policy draft, store checklists. Not legal advice, not reviewed |
| Child usability | planned | `CHILD_USABILITY_TEST_PLAN.md`. No test with children has happened |

Tests: 345 = 81 (`phonics_engine`) + 142 (`learning_core`) + 119 (app) + 3 integration. Details in TEST_REPORT.md. Open risks in RISK_REGISTER.md. Release verdict in RELEASE_READINESS.md.