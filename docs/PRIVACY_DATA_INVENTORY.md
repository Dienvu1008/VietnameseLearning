# Data inventory and data flow

Version 0.2 draft. Describes what the app code does today (checked against `lib/data`, `android/app/src/main/AndroidManifest.xml` and `pubspec.yaml`). It is an engineering inventory, not a legal assessment.

## 1. Summary

The app has no server, no account, no analytics, no advertising and no crash reporting. The release Android manifest does not declare the `INTERNET` permission (only the debug and profile manifests do, for tooling). Everything the app stores stays in the app's private storage on the device.

## 2. Data stored on the device

| Data | Fields | Where | Purpose | Identifies a child? | Deleted by |
|---|---|---|---|---|---|
| Learner profile | random id, nickname, mode (preschool/Grade 1), created time | SQLite (Drift), `learners` | Separate progress per child | The nickname is free text and could be a real name. The app does not currently tell parents to avoid real names (see P-4). | Delete learner |
| Attempts | id, learner id, skill, activity ids, lesson id, exercise type, mode, correct, hints, difficulty, duration, method, time | `attempts` | Review scheduling, progress | Linked to the profile | Delete learner |
| Lesson progress | learner, lesson, mode, status, viewed items, completed exercises and readings, counts, times | `lesson_progress_rows` | Resume, completion | Linked to the profile | Delete learner |
| Settings | key and value: current learner id, ink engine, parent PIN hash, salt, iteration count, failed-attempt counter and lockout time | `settings` | Preferences, parent gate | No. The PIN is stored as a PBKDF2-HMAC-SHA256 hash with a random salt (ADR-0013), not as the PIN. | Clear PIN (after erasing learner data) |
| Voice recordings | id, learner id, reading id, file path, time, length, and the WAV file | `recordings` plus a file in the app documents folder | The child hears their own reading | Yes. A voice is personal data. | Parent area (one, per reading, per learner), delete learner |
| Handwriting | Strokes are kept in memory during an exercise and are not saved. | Memory only | Trace check | No | App exit |

No real name, birth date, e-mail, phone number, location, contacts, photos, advertising id or device id is requested or stored.

## 3. Permissions and device features

| Item | Use | Notes |
|---|---|---|
| `RECORD_AUDIO` (Android), microphone (Windows) | Reading practice recording, started by the child tapping record. | The permission is requested at first use. A cancelled recording and the recording in progress at pause are deleted. |
| System text to speech (`flutter_tts`) | Reads lesson text when no recording exists. | The app passes lesson text to the platform voice. A platform voice engine may process text on the network (some Android and Windows voices do). That is the platform's behaviour. The app cannot see or control it. This is listed as an open item for the privacy policy. |
| Network | None requested in release builds. | |
| Backup | Android `allowBackup="false"`. | Recordings and progress are not copied to cloud backup by the OS. Losing the device loses the data. |

## 4. Data flow

```
child input ──▶ app (memory) ──▶ SQLite and WAV files in app-private storage
                                 │
                                 └─▶ parent area: view, delete (PIN optional)

lesson text ──▶ platform TTS engine ──▶ speaker      (platform may use its own network voice)
microphone  ──▶ app ──▶ WAV file in private storage  (never leaves the device)

No path leaves the device from the app's own code.
```

## 5. Third-party components

All dependencies are listed with licences in `docs/LICENSES.md`. Relevant to data: `record` (microphone), `audioplayers` (playback), `flutter_tts` (platform TTS), `drift` and `drift_flutter` (local database), `path_provider`. None is configured to send data. A dependency update could change behaviour, so `docs/LICENSES.md` and the Android permission list should be re-checked at each release. `tools/license_audit.dart --check` covers licences, not behaviour.

## 6. Retention

Data is kept until a parent deletes it or the app is uninstalled. There is no automatic expiry. Whether an expiry is wanted is an owner decision (open item P-3 in the checklists).

## 7. Gaps and open items

- P-1: A privacy policy URL is needed for both stores and must be hosted by the owner. A draft is in `PRIVACY_POLICY_DRAFT.md`.
- P-2: The platform TTS network behaviour needs to be confirmed per platform and described accurately.
- P-3: No data export. Deletion exists. Decide whether export is needed.
- P-4: The nickname field accepts any text. The app shows no hint to avoid real names. Add one, or a length limit.
- P-5: Windows app data location and uninstall behaviour for recordings need verification on a clean machine.
- P-6: A legal review is needed before any store submission. Nothing in this repository is a legal opinion.
