# Testing strategy

| Level | Tooling | What it covers |
|---|---|---|
| Unit (pure Dart) | `dart test` in `packages/*` | Unicode, tones, syllable parsing and spans, timeline and controller, exercise evaluation, trace check, mastery, progress service, reading alignment, content loader and validator |
| Content | `validate_content` CLI + tests that mutate the demo pack | Every validator rule has a test that breaks the pack and expects the error code |
| Widget | `flutter test` | Mode selection, lesson map, animation controls, each exercise widget, handwriting surface, reading screen, parent area |
| Storage | `flutter test` with Drift in memory and on-disk files | Repositories, migrations, restart persistence |
| Integration | `flutter test integration_test` on Windows | Launch, choose mode, open lesson, animation, exercises, reading, progress after restart |
| Platform | `flutter build windows`, `flutter build apk` | Builds. Android runtime and microphone/stylus behaviour need a device and are listed as unverified until run |

Rules:
- Tests must not mock away the behaviour under test. Domain tests use real packs; fakes are used only for platform plugins (audio, recorder, TTS).
- A regression test accompanies each fixed bug.
- Each phase records counts in `TEST_REPORT.md`.

CI (`.github/workflows/ci.yml`): path-filtered jobs run format and analysis, package tests, content validation, app tests; builds for Windows and Android run on pushes to `main` and on tags, not on every pull request commit. Dependabot proposes weekly updates for pub and GitHub Actions.