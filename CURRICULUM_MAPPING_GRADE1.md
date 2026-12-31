# Curriculum mapping: Grade 1

Curriculum `vn.literacy.app` 0.1.0, stage `primary.grade1`. **Draft. Not seen by an educator. The source text was not read.**

Machine-generated coverage: [docs/COVERAGE_REPORT.md](docs/COVERAGE_REPORT.md).

## Sources

| Source | What we know | What we do not know |
|---|---|---|
| Chương trình giáo dục phổ thông môn Ngữ văn, attached to Circular 32/2018/TT-BGDĐT of 26 December 2018, Ministry of Education and Training | The document exists, its number and issuing date (from the title of the amending circular on chinhphu.vn and from citations). The programme is organised by skill areas: reading, writing, speaking and listening, with knowledge of the language | The Grade 1 requirement text. We do not know the current wording, and **numbers** such as reading speed or dictation length are deliberately not encoded |
| Circular 17/2025/TT-BGDĐT, amending parts of the programme | It exists (found on chinhphu.vn) | Its text, its date, and whether it touches Grade 1 Vietnamese |

Researched 2026-12-31. Retrieval: `identified_text_not_retrieved`.

News dated December 2026 reports that the Ministry's curriculum revision committee for Vietnamese is reviewing the progress of learning phonics and syllables in Grade 1. The Grade 1 programme and textbooks may therefore change. **Recheck the current official text before any content is called aligned.**

## Strands used

| Domain | Strands |
|---|---|
| Knowledge of the Vietnamese language | letters, sounds, syllables and tones; spelling conventions; vocabulary |
| Reading | reading syllables, words and sentences; understanding what is read |
| Writing | handwriting; writing words and sentences |
| Speaking and listening | speaking; listening |

These follow the programme's skill areas. The strand names are ours.

## Outcomes and what covers them today

| Outcome | Covered by | Level | Note |
|---|---|---|---|
| `g1.lang.letters-and-sounds` | lessons 1, 2, 4 | practised | |
| `g1.lang.syllable-structure` | lessons 1-3 | practised | Onset + rhyme (vần) split. Method choice, see `PHONICS_EDUCATIONAL_REVIEW.md` |
| `g1.lang.tones` | lessons 3, 4 | practised | The tone is first needed for copying (lesson 1) before it is taught (lesson 3): **sequencing issue in the demo pack**, flagged by the coverage tool for `g1.write.copy-words` |
| `g1.lang.spelling-conventions` | lessons 2, 4 | practised | Only qu and k. c/k/q, g/gh, ng/ngh are not covered systematically |
| `g1.lang.topic-vocabulary` | lessons 1, 2, 4 | practised | 20 words. Far below any real programme |
| `g1.read.decode-syllables` | lessons 1, 3 | practised | |
| `g1.read.sentences` | lessons 1-4 | practised | Sentences of two to four words, most of them with "có" |
| `g1.read.fluency` | nothing | **gap** | Passages exist but nothing measures pace; the app does not score reading speed |
| `g1.read.literal-comprehension` | nothing | **gap** | No question exercise about a passage |
| `g1.write.letters-syllables` | lessons 1-3 | practised | Free writing is self-assessed |
| `g1.write.copy-words` | lessons 1-4 | practised | Typing, not handwriting |
| `g1.write.dictation` | nothing | **gap** | Needs recorded words |
| `g1.speak.say-sentence` | nothing | **gap** | Speech is not assessed by the app |
| `g1.listen.respond` | nothing | **gap** | Needs recorded short texts |

## Gaps, in order of importance

1. **Vowel and rhyme coverage.** A Grade 1 programme teaches a systematic set of vowels, rhymes, initials and spelling rules. The demo pack teaches about 20 words. This is a framework test, not a curriculum.
2. **Comprehension, speaking, listening, dictation** are not covered and, for the last three, depend on recorded audio.
3. **Writing** is checked only by tracing geometry or self-assessment. Handwriting form (stroke order, joins, letter height) is not assessed.
4. **Textbook alignment.** A textbook pack will define its own order. The coverage tool will then show how a real pack maps to these outcomes.

## Questions for an educator

See [EDUCATIONAL_REVIEW_GUIDE.md](EDUCATIONAL_REVIEW_GUIDE.md).
