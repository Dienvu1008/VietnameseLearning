# Phase 07 report: technical stabilisation

Dates: 2026-12-31. Branch `phase-07-stabilization`, PR #11, merged into `main` as `9f172ae`.

## Baseline (recorded before any change)

| Item | State found |
|---|---|
| `main` HEAD | `f198a7e` |
| CI on `f198a7e` | Run 52890476260, success (checked, not assumed) |
| Open PRs | #1-#8 and #10 (Dependabot). #9 (cupertino_icons) was already closed |
| Branch protection | none (`gh api` returned 404) |
| Verification levels | Windows built and started once; Android built, never run; no hardware testing |

## What was done and why

### CI restructuring

Review findings on the previous pipeline:

| Finding | Evidence | Fix |
|---|---|---|
| Android and Windows builds ran only on pushes, never on PRs | `if: github.event_name == 'push'` | Builds run on PRs that touch `android/**`, `windows/**`, `lib/**`, pubspecs, `packages/**`, `content/**` |
| Builds `needs:` the test jobs. A skipped prerequisite would skip the build silently | workflow structure | Every job depends only on `changes`; a `ci-ok` job (`if: always()`) is the single status to require |
| `lints 6` PRs failed with `test`/`expect` undefined | The earlier failure was reproduced as the root `flutter analyze` scanning `packages/**` without their dependencies. It was already fixed by excluding `packages/**`; with the fix, `lints 6.1.0` analyses clean in both packages and tests pass | Guard test keeps the exclusion; packages are analysed by their own job |
| Content validated only for the demo pack, and only on push | workflow | All packs and templates and curricula validated, on PRs that touch content or the engines |
| No history or secret scan; no license gate | none existed | `tools/check_hygiene.dart` (tree and history), `tools/license_audit.dart --check` |
| No scheduled regression | none | Nightly full run |

Defect found while testing the new pipeline: the license check misclassified Flutter SDK packages as `pub.dev` on GitHub runners because the path contains `hostedtoolcache`. Fixed by reading `pubspec.lock`.

Documentation: `docs/CI.md`.

### Dependabot

| PR | Diff | Decision |
|---|---|---|
| #1 upload-artifact 4→7, #2 setup-java 4→6, #3 paths-filter 3→4, #4 checkout 4→7 | action versions | Applied together in #11. CI on #11 ran every job with the new versions |
| #5 Gradle 9.3.1→9.9.4, #6 AGP 9.1.0→9.5.3, #10 Kotlin 2.4.0→2.5.0 | Android toolchain | Verified **together**: `flutter build apk --release` succeeded (58.8 MB) and CI built the APK. The first local attempt hung and was killed; the retry with verbose logging completed in 3m17s. Applied as one group |
| #7, #8 lints 5.1.1→6.1.0 | dev dependency | Applied; both packages analyse with `--fatal-infos` and pass tests |
| #9 cupertino_icons | already removed from the project | closed earlier |

All were closed as superseded by #11 (comment on each). `dependabot.yml` now groups updates (Android toolchain, actions, pub minor/patch) so combined-compatibility questions arrive as one PR. No auto-merge.

### Application quality

| Area | Finding | Action | Evidence |
|---|---|---|---|
| Start-up | Window appeared only after the content pack and database were loaded. Bootstrap measured 1.7 s in a debug build | Show a splash on the first frame, bootstrap afterwards; failure shows a friendly message and a retry | `launcher_test.dart` (2 tests); performance test prints the bootstrap time |
| Lifecycle | A recording kept running if the app was backgrounded; the animation and sound continued | Recording is cancelled and its partial file deleted on pause/inactive; the animation pauses | `lifecycle_test.dart` (3 tests) |
| Parent gate | Arithmetic question is not authentication | Optional local PIN (ADR-0013) | 9 domain tests, 5 widget tests |
| Data deletion | Verified for learner rows, attempts, lesson progress, recordings and files | No change needed | `parent_test.dart`, `pin_test.dart` |
| Memory | About 150 MB working set on Windows | Not changed | measured once |
| SQLite lifecycle and migrations | Schema version 1, `onUpgrade` empty; no previous version exists to test against | Documented; first schema change must add a migration test | ADR-0003 |
| Responsive layout, keyboard, accessibility, font scaling | Covered by the previous phase's tests; all still pass | none | `accessibility_test.dart` |
| Navigation reliability | Home screen crashed after delete-all (found and fixed earlier); no new defect | none | |

### PIN design (summary; see ADR-0013)

PBKDF2-HMAC-SHA256, random salt, 60,000 iterations in a background isolate, lockout with exponential backoff stored in settings, no recovery other than erasing the learner's data, explicit statement of the security boundary.

## Tests executed

| Suite | Count | Result |
|---|---|---|
| `phonics_engine` | 81 (added in Phase 08) | pass |
| `learning_core` (with PIN tests) | 105 at the end of this phase | pass |
| App (with PIN, lifecycle, launcher) | 104 | pass |
| Windows integration (CI) | 2 | pass |

## CI and commits

- PR #11 CI: run 52899365194 on `3c549bc`, all jobs success. The first run on the PR (52897646875) failed in `app` because of the license check defect above, which is exactly what the PR run was for.
- `main` after merge: run 52902778312 on `9f172ae`, all jobs success.

## Acceptance criteria

| Criterion | Result |
|---|---|
| CI reliable on the latest main commit | yes (52902778312) |
| Analyzer scope correct | yes, with a guard test |
| Platform PRs get platform builds | yes (PR #11 ran Android and Windows builds) |
| Dependabot updates reviewed and handled | yes |
| Existing tests green, new tests for defects | yes |
| Windows release builds | yes (local `flutter build windows --release` earlier; CI `windows` job on every run) |
| Android release builds | yes (local and CI) |
| Risks and limitations updated | yes (`RISK_REGISTER.md`) |

## Not done / limits

- Branch protection is not enabled (needs repository settings; requiring `ci-ok` is recommended).
- No Android run on a device or emulator.
- Memory and start-up were measured on one Windows PC, in debug for frame times.
- The PIN does not encrypt data at rest.
