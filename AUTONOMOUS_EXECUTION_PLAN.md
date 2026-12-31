# Autonomous execution plan: 0.1.0 to 0.2.x

Baseline: `main` at `f198a7e` (green CI run 52890476260). Updated as work packages finish.

| WP | Phase | Work package | Verification target | Status |
|---|---|---|---|---|
| 1 | 07 | Baseline record, CI restructure, hygiene and license gates | CI on a PR and on `main` | done (PR #11, main 9f172ae) |
| 2 | 07 | Dependabot review, combined Android toolchain | release APK build + CI | done |
| 3 | 07 | PIN, lifecycle, splash | unit and widget tests | done |
| 4 | 08 | Research official sources, record retrieval status | recorded in curriculum sources | done (texts not retrievable) |
| 5 | 08 | Curriculum model, validator, coverage, alignment, review states | unit tests, CLI | done |
| 6 | 08 | Preschool and Grade 1 mappings, review guide, phonics review, authoring guide | documents | done (educator review pending) |
| 7 | 08 | Original draft content: lesson 4, outcomes on lessons and exercises | validator, coverage | done |
| 8 | 09 | Audio metadata model and automated audio QA (WAV analysis) | unit tests with synthetic audio | planned |
| 9 | 09 | Recording specification, asset strategy | document | planned |
| 10 | 09 | TTS availability handling in the UI | widget tests | planned |
| 11 | 10 | Android: emulator availability check, verification plan | environment check, plan | planned |
| 12 | 10 | Windows smoke script | script run on this PC | planned |
| 13 | 10 | Canvas regression tests (built-in and Sketch) | widget tests | planned |
| 14 | 10 | Child usability test plan | document | planned |
| 15 | privacy | Data inventory, flows, policy draft, store checklists with researched requirements | documents; deletion tests exist | planned |
| 16 | 11 | Android signing configuration without secrets, R8 evaluation, identifiers, versioning | release build | planned |
| 17 | 11 | Windows packaging strategy (MSIX evaluation) | document, trial where feasible | planned |
| 18 | 11 | Release workflow with version check and dry run | workflow dry run | planned |
| 19 | final | Status documents synchronised; final report | CI on final `main` | planned |

Rules followed: every claim names its verification level; draft content is labelled; nothing is marked educator-reviewed, approved, or hardware-verified without a person doing it.
