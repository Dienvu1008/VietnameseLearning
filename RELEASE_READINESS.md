# Release readiness

Version 0.1.0 (MVP) plus the 0.2.x work (Phases 07 to 11). Verdict: **ready for owner review and sideloaded testing. Not ready for store publication.** The sections below the update note were written for the MVP and are kept for the record; where the update note disagrees, the update note is current.

Levels: **I** implemented, **U** unit tested, **W** widget tested, **G** integration tested (real engine, SQLite and assets), **P** platform verified (built, started), **H** hardware verified (real device, microphone, stylus, speaker).

## Definition of Done walk-through

| Step | Level | Notes |
|---|---|---|
| 1 Launch the application | G P (Windows) | Windows release starts and shows the window. Android: built only |
| 2 Select Pre-school or Grade 1 | W G | |
| 3 Open an original sample lesson | W G | Three lessons, both modes, from the bundled pack |
| 4 Learn a letter, syllable or word | W | |
| 5 Listen to its pronunciation | W (fake audio) | **No recorded pronunciation exists.** The app falls back to the device's computer voice, labelled as such. Not hardware verified. Silent if the device has no Vietnamese voice |
| 6 Observe an interactive spelling sequence | W | Data-driven, replay, pause, speed, step buttons, keyboard, tap a syllable. Audio-marker sync verified with synthetic markers only |
| 7 Complete exercises | W | Choice, matching, ordering, missing letter, word completion, typing, handwriting |
| 8 Write an answer | W (simulated touch, mouse, stylus) | Built-in canvas and Sketch adapter. Real stylus and touchscreen not verified |
| 9 Complete a reading activity | W (fake recorder) | Record, replay, self-assessment. Real microphone not verified |
| 10 View saved progress | W G | Parent area shows lessons completed separately from skills mastered |
| 11 Close and reopen without losing progress | G | Windows integration test reopens the SQLite file |

## Acceptance criteria per phase

| Criterion | Status |
|---|---|
| Critical automated tests pass | Yes. 269 tests (see TEST_REPORT.md) |
| Android build succeeds | Yes, 58.8 MB APK, debug-signed |
| Windows build succeeds | Yes, 32 MB folder |
| Core learning flows work offline | Yes. No network code, tested. Verified on Windows only |
| No known critical bugs | Yes, none known. Android has never been run, so absence of bugs there is unknown |
| Known limitations documented | Below and in RISK_REGISTER.md |
| A new developer can build and run | docs/BUILD_AND_INSTALL.md. Followed on the author's machine only |

## Known limitations

1. **Content.** One original demo pack: 3 lessons, 28 items, 26 exercises, 6 reading texts, 24 spelling sequences. It follows no textbook and has not been reviewed by an educator (R-01, R-02). The spelling sequences and the permissive rhyme inventory are not an official method.
2. **No human-recorded audio** (R-03). Quality of the fallback voice depends on the device. Feedback sounds are synthesised tones created for the project.
3. **Speech.** No recogniser is bundled. Reading feedback is self-assessment, or text comparison if a provider is added. Pronunciation and tone production are not assessed (R-04, ADR-0007).
4. **Handwriting.** Tracing is checked geometrically (coverage and precision). It cannot tell a well-shaped letter from a scribble that follows the path. Free writing is self-assessed (R-06).
5. **Sketch adapter** is opt-in (Parent area), tested with simulated events only, and Sketch's own reports list device behaviour as unvalidated (R-07).
6. **Mastery thresholds** are engineering estimates (R-05).
7. **Android** was never run (R-08). The release is signed with the debug key.
8. **Fonts.** System fonts, not school handwriting fonts (R-13). Emoji stand in for illustrations.
9. **Parent gate** is an arithmetic question, not authentication.
10. **Single learner per device** in the UI (the storage supports several).
11. **Start-up** takes about 3.5 s to first frame on the development PC (not profiled).
12. **No installer** for Windows; copy the Release folder.
13. **Interface language** is Vietnamese only. Developer documentation is in English.
14. **Dependabot** pull requests for major version bumps are open and unreviewed (for example `lints` 6, `actions/checkout` 7).

## Manual checks still required before wider testing

- [ ] Install the APK on a phone and a tablet. Run both modes end to end.
- [ ] Record, play back and delete a recording on Android and on Windows with a real microphone.
- [ ] Draw with a finger, a mouse and a stylus (S Pen) on both engines. Compare the built-in canvas and Sketch.
- [ ] Check TTS on Android (is a Vietnamese voice installed?) and Windows.
- [ ] TalkBack and Narrator pass, keyboard-only pass on Windows.
- [ ] Try the app with a child of the target age and note where they hesitate (R-12).
- [ ] Educator review of the demo sequences and syllable rules (R-01).
- [ ] Legal review for children's-app requirements (R-09).

## Before a store release

Upload keystore and release signing; app icon and splash; store listing and privacy policy; legal review; authorised content and recordings; crash-free test on real devices; decision on the textbook series.

## Update, 31 Dec 2026 (after Phases 07 to 11)

What changed for readiness:

- Android has now been installed and run on one emulator (API 34, x86_64): integration tests pass and the minified release APK starts. Still no physical device (R-08 stays open, narrowed).
- Release engineering exists: signing config reading an untracked `key.properties`, R8, version check tool, `release.yml` (never run), `docs/RELEASE_ENGINEERING.md`. No upload key exists. The current release build is debug-signed and cannot be uploaded to Google Play.
- The parent gate is the arithmetic question plus an optional PIN with lockout. Neither is authentication.
- A missing Vietnamese device voice is now shown as "no sound yet" instead of being labelled a computer voice.
- Curriculum alignment states exist. The demo pack is `educator_review_required`. No outcome or pack is `research_verified`, `educator_reviewed` or `approved`, because the official texts could not be read and no educator has reviewed anything.
- Privacy documents exist as drafts and are not reviewed by a lawyer.
- Windows has no installer and no MSIX. The zip is unsigned.

Blockers before any store publication (owner actions):

1. Upload keystore and signing secrets.
2. Original app icon and splash.
3. Legal review of the privacy policy and children's-data rules; host the policy.
4. Educator review of curriculum outcomes and phonics rules; reading of the official texts.
5. Human recordings with speaker consent, if the listing promises recorded voice.
6. Tests on physical Android devices and a clean Windows machine; a usability test with children.
7. A repeat dry run of `release.yml` before tagging (one dry run passed; secrets and draft release untested).
8. Enable branch protection on `main` requiring `ci-ok`.