# Curriculum mapping: preschool (preparing for Grade 1)

Curriculum `vn.literacy.app` 0.1.0, stage `preschool`. **Draft. Not seen by an educator. The source text was not read** (see "Sources").

Machine-generated coverage for every outcome is in [docs/COVERAGE_REPORT.md](docs/COVERAGE_REPORT.md). Regenerate it after changing content.

## Principles used

1. **Preschool is not Grade 1 made easier.** The pre-school outcomes are about listening, naming things, sound awareness, noticing print, and early hand control. The preschool path never asks a child to read a sentence unaided, to name tone marks, or to apply spelling rules. Grade 1 outcomes are not shown in preschool mode.
2. **Sound before letter, picture before word.** Initial-sound and syllable awareness come before letter recognition; word recognition comes from matching a picture with a word among few choices.
3. **No pressure.** No timers, scores or penalties. A wrong answer is met with a retry and, after three tries, the answer is shown kindly.
4. **Small amounts.** Four exercises and a one-sentence reading per lesson (`ModeConfig.preschool`).
5. **Letters are introduced in context**, inside familiar words, and only a few (c, a, o, b, qu). Nothing requires knowing the alphabet.

## Sources

| Source | What we know | What we do not know |
|---|---|---|
| Chương trình Giáo dục mầm non, consolidated text 01/VBHN-BGDĐT, 13 April 2021, Ministry of Education and Training | Number and date, from citations in articles of the Vietnamese Journal of Educational Sciences. It is organised in developmental domains that include language and physical development | The text itself was not retrievable here. Age-group objectives and wording are **not verified** |

Researched 2026-12-31. Retrieval status: `secondary_only`.

## Outcomes and what covers them today

| Outcome | Strand | Covered by | Level | Note |
|---|---|---|---|---|
| `pre.lang.listen-simple-prompts` | Listening and speaking | nothing | **gap** | Needs recorded instructions. The app only has on-screen and computer-voice prompts |
| `pre.lang.name-familiar-things` | Listening and speaking | lessons 1-4 | practised | Picture-to-word choices. Spoken naming is not assessed |
| `pre.lang.initial-sound` | Sound awareness | lesson 4 | practised | With a computer voice the child can hear the words; real recordings are needed to trust the sounds |
| `pre.lang.syllable-awareness` | Sound awareness | lesson 1 (animation) | lesson only | The syllable-by-syllable animation shows it; no exercise checks it |
| `pre.lang.tone-difference` | Sound awareness | lesson 3 | lesson only | Needs recordings: computer-voice tones are unreliable |
| `pre.lang.print-carries-meaning` | Print | lessons 1-2 | lesson only | |
| `pre.lang.letter-recognition` | Print | lessons 1, 4 | practised | |
| `pre.lang.word-picture-match` | Print | lessons 1-4 | practised | |
| `pre.lang.repeat-short-sentence` | Listening and speaking | lessons 1-3 (reading) | lesson only | The reading activity records and replays; speech is judged by an adult. Depends on `listen-simple-prompts`, which is a gap |
| `pre.motor.trace-lines-curves` | Fine motor | lesson 1 | practised | Geometric check only |
| `pre.motor.trace-letters` | Fine motor | lessons 1-2 | practised | Letters c and o only |

## Gaps and cautions

- **No recorded Vietnamese audio.** Outcomes about hearing (initial sounds, tones, listening to prompts) cannot be trusted until real recordings exist (`PHASE_09_REPORT.md`).
- **Other developmental domains** (physical, social-emotional, aesthetic) are outside this app; only the parts that prepare for literacy are mapped.
- **Age appropriateness** of the amount, pace and wording is untested with children (`CHILD_USABILITY_TEST_PLAN.md`).
- **Tone awareness in preschool** may be too much for some children. An educator should decide whether it stays.
- The app shows letters as printed characters in a system font. Many preschool programmes use school handwriting fonts.

## Questions for an educator

Listed in [EDUCATIONAL_REVIEW_GUIDE.md](EDUCATIONAL_REVIEW_GUIDE.md), section "Open questions".
