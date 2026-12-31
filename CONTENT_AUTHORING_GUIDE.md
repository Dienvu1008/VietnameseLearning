# Content authoring guide

How to add or change lessons without breaking anything. The file formats are in `docs/CONTENT_PACK_FORMAT.md`; the curriculum link is in `CURRICULUM_FRAMEWORK.md`. This guide is the workflow.

## Principles

- **Original or licensed only.** Do not copy textbook text, pictures or recordings. Record the license of every asset.
- **Draft until reviewed.** New content starts as `educator_review_required`. Only a named educator's entry in `review.history` can raise it.
- **Every exercise names the outcome it gives evidence for.** If you cannot name one, ask whether the exercise belongs.
- **Stable ids.** Lowercase ASCII, dots and dashes. Never reuse an id for something else.

## Workflow

1. **Pick outcomes.** Open `docs/COVERAGE_REPORT.md`. Choose outcomes marked `GAP` or `lesson only` for the mode you are writing.
2. **Add items** to `lexicon.json`: letters, syllables, words. Use NFC text. Run the validator early: it rejects invalid syllables and tells you which teaching rules a word depends on.
3. **Add a sequence** for each word in `sequences.json`. For most words use a generator, for example `{"parts": ["onset", "nucleus", "coda"], "finalWord": true}`. Write explicit `steps` only when the method needs a special order. Add a `note` naming the method you follow.
4. **Add exercises** to `exercises.json` with `items` (skills practised) and `outcomes`. Difficulty 1 to 5. Choose types that fit the outcome (matching for picture-word, missing letter for letter knowledge, typing for copying).
5. **Add a reading** if the lesson has one. Keep sentences short; reading text is validated for Unicode and each word is checked as a syllable (warnings for names and loan words).
6. **Add the lesson file** `lessons/lNN.json`: `order` (continuous from 1), `topic`, `objectives`, and per mode `learn`, `exercises`, `readings` and `outcomes`. A mode that is missing is simply not offered.
7. **Update checksums** if you added or changed audio or images: `dart run learning_core:update_checksums PACK_DIR`.
8. **Validate**: `dart run learning_core:validate_content PACK_DIR`. Fix every error. Read each warning.
9. **Check coverage**: regenerate the report and look for prerequisite problems (an outcome used before its prerequisite).
10. **Preview in the app** (`flutter run -d windows`). Add the pack folder to `pubspec.yaml` assets if it is a new pack.
11. **Run the checks** (`tools/check_all.ps1`). CI validates every pack in `content/packs/`.
12. **Request review.** Give the reviewer `EDUCATIONAL_REVIEW_GUIDE.md`.

## Reports the tools give you

| Report | Command | What it finds |
|---|---|---|
| Validation | `validate_content PACK` | Duplicate ids, broken references, invalid Unicode or syllables, missing or changed assets, bad exercises, sequences that cannot be built, ordering gaps, outcomes that do not exist, outcomes of the wrong stage, a pack claiming more review than its outcomes |
| Curriculum validation | `validate_curriculum DIR` | Duplicate or malformed ids, broken references, prerequisite cycles, outcomes without a source, review states that claim an expert or a read source that does not exist |
| Coverage | `curriculum_report CURRICULUM PACK... --out FILE` | Outcomes not covered, covered only by a lesson, or practised; prerequisites taught later than the outcome that needs them |
| Audio completeness | `audio_report PACK` | Items and sentences without recordings; recordings that are missing, empty, clipped or wrong length (Phase 09) |
| Unused content | part of validation | Items, exercises, readings and assets nothing refers to |
| Teaching-rule dependencies | part of validation (`pedagogy.review`) | Which review points the words depend on |

Duplicate detection is by id (error). Near-duplicate exercises are not detected automatically; check by eye.

## Templates

`content/templates/pack/` contains a minimal, valid pack with one lesson. Copy it, rename ids, then follow the workflow. (The template is validated in CI, so it cannot rot.)

## What not to do

- Do not set `curriculum.official` to `true` without written permission from the rights holder. The validator refuses it for the demo series.
- Do not set a review status above `educator_review_required` yourself.
- Do not put copyrighted text, pictures or audio into a pack, even for testing.
- Do not rely on pronunciation from computer voices in content decisions.
