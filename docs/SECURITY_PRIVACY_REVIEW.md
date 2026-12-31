# Security and privacy review (Phase 06)

Scope: the code in this repository at the MVP stage. This is an engineering review, not a legal one (see RISK_REGISTER R-09).

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | The app opens no network connections | Pass | `test/quality_guards_test.dart` scans `lib/` and both packages for HTTP, socket and WebSocket use. The only network access is `flutter pub get` at build time |
| 2 | No analytics, advertising, crash-reporting or cloud SDKs | Pass | The same test forbids a list of packages (Firebase, Supabase, Sentry, ad and analytics SDKs, `speech_to_text`) in all three `pubspec.yaml` files |
| 3 | Android requests only the microphone | Pass | The test reads `AndroidManifest.xml`: exactly `RECORD_AUDIO`. `INTERNET` appears only in Flutter's debug and profile manifests |
| 4 | Android backups disabled so recordings are not copied to cloud backups | Pass | `android:allowBackup="false"`, asserted by the test |
| 5 | Recordings never leave the device | Pass (by construction) | No upload code exists. The default `SpeechRecognizerPort` is `NoSpeechRecognizer`; providers must declare `processesOnDevice` |
| 6 | Only the latest recording per reading is kept | Pass | `reading_test.dart`: "only the newest recording of a reading is kept" |
| 7 | Cancelled or failed recordings leave no file | Pass | `RecordPackagePort` deletes the partial file; widget tests cover cancel on leave and both failure paths |
| 8 | A parent can delete one recording or all data | Pass | `parent_test.dart` checks that rows and files are removed |
| 9 | Personal data minimised | Pass | A learner is a fixed nickname plus a mode. No name, birth date, email, location or device id |
| 10 | No secrets in the repository | Pass | No keys, tokens or keystores. `.gitignore` covers `key.properties`, `*.keystore`, `.env` |
| 11 | Content is validated before use | Pass | Checksums, id patterns, Unicode and reference checks in `validatePack` |
| 12 | SQL injection | Not applicable | Drift generates parameterised queries. The only raw SQL is fixed `CREATE INDEX` and `PRAGMA` text |
| 13 | Path traversal in content sources | Pass | `DirectoryContentSource` rejects `..` and absolute paths (tested) |
| 14 | The parent gate is not a security control | Documented | The arithmetic gate keeps small children out. A PIN is future work |
| 15 | Third-party licenses | Pass | `docs/LICENSES.md`: BSD-3, MIT, Apache-2.0 and BSD-2 only. The OFL notice for the bundled font is registered in the license page |
| 16 | Windows data at rest | Note | The database and recordings are in the user's Documents folder, readable by that user, not encrypted |
| 17 | Debug-signed Android release | Open | Do not distribute it. See BUILD_AND_INSTALL.md |
| 18 | Store and legal requirements for children's apps (COPPA, GDPR-K, Vietnamese data rules, store policies) | Open | Needs a legal review before publication |

No defect required a code change beyond the guard tests added in this phase.
