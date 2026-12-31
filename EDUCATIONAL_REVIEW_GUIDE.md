# Educational review guide

For a Vietnamese literacy educator (preschool or Grade 1 teacher, curriculum specialist) who is asked to review this project's content. You do not need to read code. Nothing in the project has been reviewed yet; your review is what turns "draft" into something a child can rely on.

## What you are reviewing

| Material | Where | Status now |
|---|---|---|
| Curriculum outcomes | `content/curricula/vn.literacy.app/curriculum.json`, summarised in `CURRICULUM_MAPPING_PRESCHOOL.md` and `CURRICULUM_MAPPING_GRADE1.md` | `educator_review_required` |
| Demo lessons, exercises, readings, spelling sequences | `content/packs/demo_original/` (the app shows them) | `educator_review_required` |
| Phonics rules in the engine | `PHONICS_EDUCATIONAL_REVIEW.md` | needs confirmation |

You can review in the running app (Windows or Android) with a printed copy of the tables, or from the JSON.

## How to record your review

Add an entry to the `review.history` of the outcome, or to the pack's `alignment.review.history`:

```json
{"reviewer": "Your name", "role": "Grade 1 teacher, school", "date": "2027-02-01", "result": "educator_reviewed", "notes": "Changes requested: ..."}
```

and set `status` to the same value. The validator refuses `educator_reviewed` and `approved` without a named reviewer. Use `educator_review_required` if you want changes first, and describe them in `notes`. Never mark `approved` on behalf of someone else.

## Checklist

Tick or comment per lesson (1-4) and per mode.

### 1. Phonics correctness
- [ ] Every word is spelled correctly, with correct tone marks.
- [ ] Every syllable shown split into parts (initial, medial, vowel, final, tone) matches how you would teach it.
- [ ] The parts named in the animations (onset, rhyme/vần, nucleus, final) match the terms your method uses. Which Vietnamese terms should the interface use? (The animation currently shows the letters, not the terms.)
- [ ] Words with c/k/qu, gi, medial o/u (hoa, thuyền, khuya) are appropriate at this stage.

### 2. Teaching sequence
- [ ] Order inside a word (e.g. c, on, con, c, á, cá, con cá) is sensible. What order would you use?
- [ ] Order of lessons: letters before tones? Tones before copying words? (The coverage report shows copying is used in lesson 1 and tones taught in lesson 3.)
- [ ] Are there prerequisites missing (letters or sounds used before they are taught)?

### 3. Tone-mark convention
- [ ] Modern (`hòa`, `thủy`) or traditional (`hoà`, `thuỷ`) for the target school? The pack default is modern.

### 4. Vocabulary
- [ ] Words are familiar to a 5-7 year old and appropriately frequent.
- [ ] No regional or dialect word that would confuse children outside one region.
- [ ] Pictures (emoji placeholders) are acceptable stand-ins and not misleading (for example the crane, the flamingo).

### 5. Age appropriateness and difficulty
- [ ] Preschool exercises avoid pressure and do not require reading unaided.
- [ ] Amount per lesson (4 exercises, one sentence) is right for preschool; 5-7 exercises plus a passage for Grade 1.
- [ ] Difficulty ratings (1-5) match your judgement.
- [ ] Feedback wording (in Vietnamese) is warm and correct.

### 6. Reading
- [ ] Sentences are natural Vietnamese, and short enough. ("Bò có kẹo." is deliberately silly; is that acceptable?)
- [ ] Passages are suitable for Grade 1 at this point in the sequence.

### 7. Writing
- [ ] Tracing guides for c and o are acceptable shapes. Is tracing without stroke order acceptable for preschool?
- [ ] Is typing a word a valid substitute for handwriting practice in Grade 1? What else is needed?

### 8. Regional pronunciation
- [ ] The app stores no phonetic transcription because pronunciation varies by region. Which pronunciation should recordings follow, and should regional voices be offered?
- [ ] Are there words in the pack that are pronounced differently in a way that affects spelling (for example d/gi/r, tr/ch, s/x, l/n)?

### 9. Developmental appropriateness
- [ ] Session length, number of steps and amount of text on screen.
- [ ] Is the parent area wording clear? Is the statement "finishing a lesson is not mastery" understandable?

### 10. Misconceptions and difficulties to watch
Please list what children typically confuse that the app should address or avoid (tone vs vowel, `c`/`k`/`q`, `ng`/`ngh`, `gi`/`d`, `ă` vs `â`, `uô`/`ua`, etc.).

## Open questions

These need an educator's decision. The project proceeds with the "current choice" until you answer.

| # | Question | Current choice | Where it matters |
|---|---|---|---|
| Q1 | Which textbook series, if any, should a real pack follow? | None; original demo content | Everything |
| Q2 | Modern or traditional tone-mark placement? | Modern, configurable per pack | Display of hòa, thủy |
| Q3 | Split syllables into initial + rhyme (vần)? Or sound by sound? Or by letters? | Initial + rhyme, then whole syllable | Spelling animation |
| Q4 | How are `qu` and `gi` taught? | `qu` and `gi` are single initial consonants | Lesson 2, 4 |
| Q5 | Which regional pronunciation do recordings follow? | Undecided; no recordings exist | Audio |
| Q6 | Is tone awareness appropriate for preschool? | Included, listening only (lesson 3) | Preschool lesson 3 |
| Q7 | Is Grade 1 reading speed to be assessed by the app? | No | Fluency outcome |
| Q8 | What dictation length and what words? | Not implemented | Dictation outcome |
| Q9 | Are single-word picture-matching exercises adequate for "word recognition" in preschool? | Yes | Preschool |
| Q10 | Are the review points in `PHONICS_EDUCATIONAL_REVIEW.md` acceptable? | Permissive | Engine |
| Q11 | Is the sequence of lessons acceptable (letters, tones, copy)? | Order 1 to 4 as built | Pack |
| Q12 | Which outcomes from the official programme are missing? | See mapping docs | Curriculum |
| Q13 | Is the `curriculum.json` wording accurate to the official text (once someone reads it)? | Not verified | Curriculum |
