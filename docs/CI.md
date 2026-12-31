# Continuous integration

Workflow: `.github/workflows/ci.yml`. Tool versions are pinned (Flutter 3.47.2, Dart 3.13.2) so a result means the same thing today and next month. Upgrade them in a dedicated pull request.

## When things run

| Event | What runs |
|---|---|
| Pull request | Only the jobs whose paths changed (table below). `hygiene` always runs |
| Push to `main`, tag `v*`, manual run | Everything |
| Nightly (03:17 UTC) | Everything, to catch breakage from toolchain or dependency drift |

| Job | Runs on a PR when these change | What it checks |
|---|---|---|
| `hygiene` | always | No signing keys, `.env`, recordings or known secret patterns in the tree **or the git history** (`tools/check_hygiene.dart`) |
| `packages` (matrix: `phonics_engine`, `learning_core`) | `packages/**`, `tools/**` | `dart pub get`, format, `dart analyze --fatal-infos`, `dart test`, each package on its own |
| `content` | `content/**`, `packages/learning_core/**`, `packages/phonics_engine/**` | Validates **every** pack in `content/packs/` (schema, checksums, references, Unicode, syllables, curriculum references) |
| `app` | `lib/**`, `test/**`, `integration_test/**`, pubspecs, analysis options, `packages/**`, `content/**`, `tools/**`, `android/**`, `windows/**` | Generated Drift code is current, format, `flutter analyze --fatal-infos`, license check (`tools/license_audit.dart --check`), all widget, storage, accessibility and guard tests |
| `android` | `android/**`, `lib/**`, pubspecs, `packages/**`, `content/**` | `flutter build apk --release` |
| `windows` | `windows/**`, `lib/**`, pubspecs, `packages/**`, `content/**` | `flutter build windows --release` |
| `integration-windows` | same as `app` | `integration_test/app_test.dart` on a Windows runner (real engine, assets, SQLite file) |
| `ci-ok` | always | Fails if any job failed or was cancelled. Skipped jobs are fine |

A documentation-only pull request runs `changes`, `hygiene` and `ci-ok`, and nothing else.

Any change under `.github/**` runs every job, because a workflow edit can break any of them.

## Design notes

- **No downstream `needs`.** Jobs depend only on `changes`. Earlier, build jobs needed the test jobs, so a skipped prerequisite would have silently skipped the build. Now every job decides for itself, and `ci-ok` is the single required status.
- **Analyzer scope.** `analysis_options.yaml` at the root excludes `packages/**`, so `flutter analyze` does not try to analyze package tests against the app's dependency set. Packages are analyzed by their own job with their own dependencies. `test/quality_guards_test.dart` fails if that exclusion disappears. (The first CI failure of this repository was exactly this: package tests reported `test` and `expect` as undefined when analyzed from the app.)
- **Artifacts** are uploaded only for pushes, tags and nightly runs, never for pull requests.
- **Branch protection** is not enabled by this repository's files. To enforce it, require the `ci-ok` status on `main` in the GitHub settings.
- **Dependabot** (`.github/dependabot.yml`) groups routine updates and ignores majors of the Android toolchain until they are evaluated together. See `docs/DEPENDENCIES.md`.

## Running the same checks locally

`powershell -File tools/check_all.ps1` runs the package, content and app checks. `dart run tools/check_hygiene.dart` and `dart run tools/license_audit.dart --check` run the repository checks.
