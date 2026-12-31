# Phase 08 report: educational foundation

Branch `phase-08-curriculum`. Engineering complete; **nothing is educator-approved** and the official source texts were **not retrieved**.

## Research record

Searches on 2026-12-31 (web search and page fetch from this environment). Official portals (chinhphu.vn, vbpl.vn, moet.gov.vn) either returned no extractable text or could not be reached; the full programme texts were therefore not read.

| Document | Authority | Number | Date | How confirmed | Retrieval |
|---|---|---|---|---|---|
| Chương trình giáo dục phổ thông (Ngữ văn programme attached to the circular) | Bộ GD&ĐT | 32/2018/TT-BGDĐT | 26 Dec 2018 | Title of the amending circular on chinhphu.vn; citations in VJES articles | identified, text not retrieved |
| Amendments to the above | Bộ GD&ĐT | 17/2025/TT-BGDĐT | not recorded | chinhphu.vn page found by search (https://chinhphu.vn/?docid=215347&pageid=27160); text not extractable | identified, text not retrieved |
| Chương trình Giáo dục mầm non, consolidated | Bộ GD&ĐT | 01/VBHN-BGDĐT | 13 Apr 2021 | Citations in VJES articles | secondary only |

Also found: a December 2026 news item says the Ministry's Vietnamese curriculum revision committee is reviewing the progress of learning phonics and syllables in Grade 1. The Grade 1 programme may change.

Consequence: structure (stages, skill areas) is based on the documents' known organisation; **outcome statements are the project's own working objectives**; numeric requirements are not encoded; every source is flagged and the validator refuses `research_verified` while a cited source has not been read.

## What was built

| Item | Where | Tests |
|---|---|---|
| Curriculum model, loader, validator | `learning_core/lib/src/curriculum/`, CLI `validate_curriculum` | 27 tests in curriculum_test.dart (curriculum rules, alignment, backward compatibility, coverage) |
| Review states and honesty rules | same | included above |
| Pack alignment (`alignment`, lesson and exercise `outcomes`), checks in `validate_content` | `content_models.dart`, `content_validator.dart` | included above |
| Coverage report and prerequisite-order check | `curriculum_coverage.dart`, CLI `curriculum_report`, `docs/COVERAGE_REPORT.md` | included above |
| Phonics review points and suitability flags | `phonics_engine/lib/src/pedagogy.dart`, validator summary `pedagogy.review` | 4 tests |
| Curriculum data: preschool 11 outcomes, Grade 1 14 outcomes, 3 sources | `content/curricula/vn.literacy.app/` | validated in CI |
| Demo pack alignment and a fourth lesson (first sounds; 5 new words, 8 exercises, 2 readings) | `content/packs/demo_original/` | pack tests, coverage tests |
| Authoring workflow, template pack, reports | `CONTENT_AUTHORING_GUIDE.md`, `content/templates/pack/` | template validated in CI |
| Draft status shown in the Parent area | `parent_screen.dart` | 1 widget assertion |

Documents: `CURRICULUM_FRAMEWORK.md`, `CURRICULUM_MAPPING_PRESCHOOL.md`, `CURRICULUM_MAPPING_GRADE1.md`, `EDUCATIONAL_REVIEW_GUIDE.md`, `PHONICS_EDUCATIONAL_REVIEW.md`, `CONTENT_AUTHORING_GUIDE.md`, ADR-0010 to ADR-0012.

## Findings from the coverage tool (real, not cosmetic)

- Preschool: 6 of 11 outcomes practised, 4 lesson-only, 1 gap (`listen-simple-prompts`, needs recordings).
- Grade 1: 9 of 14 practised, 5 gaps (fluency, literal comprehension, dictation, speaking, listening).
- Sequencing problem in the demo pack: `g1.write.copy-words` is used in lesson 1 but its prerequisite `g1.lang.tones` is taught in lesson 3. Recorded as an open question for the educator; not silently "fixed".
- The pack validator found that Vietnamese-only text rules reject English prompts in the authoring template. That is intended.

## Phonics review outcome

The parser stays as it is. Nine review points are documented with the engine's current behaviour and a question for the educator; the validator lists which points a pack's words depend on (demo pack: medial-analysis 4 words, qu-onset 1, open-closed-diphthong 6, c-k-q-spelling 1). The modern and traditional tone-mark conventions are both accepted; display is per pack. No official ruling was found or claimed.

## Acceptance (engineering)

| Criterion | Result |
|---|---|
| Official sources researched and recorded | Identified and recorded with honest retrieval status. **Primary texts not read** |
| Separate preschool and Grade 1 mappings | yes |
| Curriculum model implemented and documented | yes |
| Packs reference outcomes; validator checks them | yes |
| Existing packs backward compatible | yes (tested) |
| Draft distinguishable from approved | yes (review states, validator rules, Parent area text) |
| Phonics rules have a documented review | yes |
| Coverage reports identify gaps | yes |
| New tests pass | yes (81 + 132 + 104) |

## Remaining, needs a person

An educator must answer the 13 questions in `EDUCATIONAL_REVIEW_GUIDE.md`. Someone with access to the official portals should read the programme texts and update `retrieval` to `primary_text_read` where done; only then can outcomes become `research_verified`.
