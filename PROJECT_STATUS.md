# Project status

Updated at the end of the autonomous run. Levels: **I** implemented, **U** unit tested, **W** widget tested, **G** integration tested, **P** platform verified (built and started), **H** hardware verified (real device).

Nothing in this project is hardware verified.

| Area | Level | Notes |
|---|---|---|
| Documents, ADRs, risk register (Phase 00) | done | |
| `phonics_engine` | I U | 77 tests, 189-word corpus. Rhyme inventory is permissive, not official (R-01) |
| Content pack model, loader, validator, CLI, checksum tool | I U G | Validator rules each covered by a mutation test; pack also validated from Flutter assets in an integration test |
| Demo content pack | I | Original, CC0, 3 lessons, both modes. No human audio (R-03) |
| Timeline, controller, audio-marker sync | I U W | Marker sync tested with synthetic markers only |
| Spelling animation UI | I W | Replay, pause, speed, step buttons, dots, keyboard, tap a syllable |
| Exercises: choice, matching, ordering, missing letter, word completion, typing | I U W | |
| Handwriting: built-in canvas | I U W | Trace check is geometric. Free writing is self-assessed |
| Handwriting: Sketch adapter | I W | Opt-in. Simulated pointers only. See ADR-0006 |
| Audio playback, computer-voice fallback | I W | Plugins built into Windows and Android; tests use fakes |
| Recording, playback, deletion | I W | `record` plugin builds on both platforms; microphone not exercised |
| Speech recogniser port | I W | No provider bundled. Fake provider tested |
| Reading text comparison | I U W | Labelled as text comparison, not pronunciation |
| Progress storage (Drift/SQLite) | I U G | Restart persistence verified on Windows |
| Mastery model, weak skills, review planner | I U W | Thresholds are estimates (R-05) |
| Review sessions and home banner | I U W | |
| Parent area (progress, recordings, deletion, ink engine, licenses) | I W | Arithmetic gate |
| Events for a future reward kit | I U | `lesson_completed`, `exercise_completed`, `skill_progressed`, `reading_activity_completed`. No consumer |
| Accessibility | I W | Automated guidelines and font scale. No manual screen-reader pass |
| Offline and privacy guards | I W | Tested by scanning source and manifest |
| CI | I G | All jobs green on 41b4236, including Windows integration tests and both builds on GitHub runners |
| Windows release build | P | 32 MB; starts and creates its database |
| Android release build | P (build only) | 58.8 MB, debug-signed, never installed or run |

Tests: 269 (77 + 96 + 93 + 3 integration). Details in TEST_REPORT.md. Open risks in RISK_REGISTER.md. Release verdict in RELEASE_READINESS.md.
