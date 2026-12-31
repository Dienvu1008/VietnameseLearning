# Technical roadmap

Phases run in order. A phase is done when its tests pass, its documentation is updated and its work is committed. "Done" always names the verification level: **implemented**, **unit tested**, **integration tested**, **platform verified**, **hardware verified**.

| Phase | Scope | Exit criteria | Status |
|---|---|---|---|
| 00 Investigation and architecture | Environment, Sketch review, repo, docs, content format, risks | Documents committed; repository exists on GitHub | Done |
| 01 Learning foundation | App shell (Android, Windows), mode selection, lesson map, content loading from pack, Drift persistence, progress basics, audio foundation, responsive layout | App launches on Windows; Android builds; lesson loads from pack; progress survives restart | Done. Android is build-verified only |
| 02 Phonics and animation | Syllable model, tone handling, sequences, timeline, audio sync, interactive word view, replay/pause/speed | Words animate from data; tone/Unicode edge cases tested | Done. Audio-marker sync tested with synthetic markers |
| 03 Handwriting and exercises | Exercise runner for all types, answer checking, keyboard/mouse/touch input, ink surface, trace check, Sketch adapter, persistence of results | A sample lesson with every exercise type can be completed | Done. Handwriting tested with simulated pointers only |
| 04 Reading and speech | Reading UI, microphone permission, recording and replay, lifecycle, recogniser port, text comparison, feedback | Record/replay works on Windows; failures handled; works with no recogniser | Done in software. Real microphone recording not verified |
| 05 Adaptive learning | Skill tracking, attempt history, mastery policy, weak skills, review recommendations, parent summary | Completed ≠ mastered; recommendations shown; state survives restart | Done |
| 06 Quality and release | End-to-end tests, builds, accessibility and performance review, offline check, license and privacy review, release docs | Tests pass; Windows and Android builds succeed; limitations documented | Done except the manual device checks in RELEASE_READINESS.md |

| 07 Stabilization | CI restructuring, dependency upgrades, quality fixes, optional parent PIN | CI green with a single gate job; Dependabot PRs resolved | Done, merged (PR #11) |
| 08 Educational foundation | Curriculum model, alignment and review states, coverage report, phonics review points, authoring docs | Validator enforces review rules; docs written | Done, merged (PR #12). Official texts not retrieved; no educator review |
| 09 Audio infrastructure | Audio metadata, technical audio QA, honest computer-voice fallback, recording spec | Tests on synthetic WAVs; spec written | Done, merged (PR #13). No human recordings |
| 10 Verification and privacy | Android emulator run, Windows smoke script, canvas regression tests, usability plan, privacy documents | Documented results with limits | Done in software. No physical device, no children |
| 11 Release engineering | Signing config, R8, version check, release workflow, MSIX evaluation | Builds succeed; nothing published | Done as preparation. Workflow never run; no keys |

## Priorities inside the MVP

1. Correct, tested syllable and sequence engine.
2. A lesson a child can complete end to end offline.
3. Honest progress and mastery.
4. Recording and replay for reading.
5. Sketch integration, if it can be isolated cleanly.

## Deferred (post-MVP)

Authorised textbook pack, human-recorded audio, acoustic pronunciation assessment, authoring GUI, cloud sync, parental accounts, `PlayfulLearningKit` adapter, iOS/macOS/Linux/web.
