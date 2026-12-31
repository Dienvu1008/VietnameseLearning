# Privacy and child safety

## Principles
1. Collect the minimum. A learner profile has a nickname and a learning mode. No real name, birth date, email, location or device identifiers.
2. Local first. Progress, settings and recordings stay on the device. The app works with no network and requests none.
3. No advertising, no analytics, no crash reporting that includes personal content.
4. Voice recordings are never uploaded. Any future provider that sends audio off the device requires explicit parental consent, a clear explanation and a switch that is off by default.

## Recordings
- Created only when the child taps record on a reading activity, after the system microphone permission is granted.
- Stored in the app's private documents folder as WAV files with a metadata row (learner, reading, time, length).
- The parent area lists recordings and can delete one, all for a reading, or all for a learner. Deleting a learner removes its recordings, attempts and lesson progress.
- Temporary files from cancelled or failed recordings are removed.
- Recordings are not included in backups the app creates (there are none in the MVP).

## Parent area
An arithmetic gate keeps young children out of progress, recordings and deletion. A parent can also set an optional 4 to 8 digit PIN (ADR-0013): it is stored as a salted PBKDF2 hash, wrong tries lock the gate for a growing time, and there is no recovery code. A forgotten PIN is cleared only by erasing the learner data first. Both are speed bumps against a young child, not protection against someone with access to the device storage.

## Text to speech
Device TTS is a fallback when no recorded audio exists and runs through the system voice. The UI says when a computer voice is used. The text spoken is lesson content, not personal data.

## Future cloud features (not in the MVP)
Would require: a privacy policy, verifiable parental consent appropriate to the jurisdiction (for example COPPA in the United States, GDPR-K in the EU, and Vietnamese personal data protection rules), data export and deletion, and a data protection impact assessment. None of this has been done, so no cloud feature is enabled.

## Related documents

`PRIVACY_DATA_INVENTORY.md` (what is stored and where), `PRIVACY_POLICY_DRAFT.md` (not for publication), `STORE_COMPLIANCE_CHECKLISTS.md`.

## Not legal advice
This document records design intent. A legal review is needed before publishing to a store, particularly for children's apps.