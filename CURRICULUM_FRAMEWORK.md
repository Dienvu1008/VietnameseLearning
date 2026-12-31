# Curriculum framework

Status: implemented and unit tested. The curriculum **data** is a draft that no educator has seen.

## Why a curriculum layer exists

The app must not depend on one textbook. Textbook series differ in order, units and method, and their content is copyrighted. What a learner is expected to be able to do changes much more slowly, and can be stated without any textbook. So the project keeps two things apart:

| Layer | Answers | Lives in | Owner of the content |
|---|---|---|---|
| **Curriculum** | What should the learner be able to do? | `content/curricula/<id>/curriculum.json` | The project, citing official documents |
| **Content pack** | What lessons and activities exist? | `content/packs/<id>/` | A rights holder (the project for the demo pack) |

A pack **references** curriculum outcome ids. The curriculum never lists lessons.

## Model

```
Curriculum
 ├─ stages            preschool, primary.grade1      (each serves one or more app learning modes)
 ├─ sources           official documents, with how they were researched
 ├─ domains           e.g. g1.reading            (belong to a stage)
 ├─ strands           e.g. g1.reading.decoding   (belong to a domain)
 └─ outcomes          LearningOutcome            (belong to a stage, domain and strand)
```

An outcome has: stable id, title, description, competencies, prerequisites (other outcome ids, same stage), knowledge units (what is taught), assessment criteria, source references, and a review record.

Requested concepts and where they are represented:

| Concept | Representation |
|---|---|
| Education stage | `stages[]` with `ageBand` and the learning `modes` it serves |
| Grade or age band | `stages[].ageBand` |
| Learning domain, strand | `domains[]`, `strands[]` |
| Expected outcomes | `outcomes[]` |
| Competencies | `outcomes[].competencies` |
| Prerequisites | `outcomes[].prerequisites` (validated: exist, no cycles) |
| Knowledge units | `outcomes[].knowledgeUnits` (free-text keys used for coverage and review) |
| Teaching sequences | `sequences.json` in the pack (how a word is built up). The curriculum says only what is taught |
| Learning activities | Exercises and readings in the pack |
| Assessment criteria | `outcomes[].assessmentCriteria` |
| Content Pack references | `lessons[].modes.<mode>.outcomes`, `exercises[].outcomes`, and the manifest `alignment` block |

## Three different statuses

These must never be confused:

| Field | Meaning | Who may set it |
|---|---|---|
| `curriculum.official` (pack manifest) | The **rights holder authorised** this content as, for example, a textbook pack | The owner, with written permission |
| `alignment.review.status` (pack) and `review.status` (curriculum, outcome) | How far a **human or a source check** has gone | See the table below |
| `license` | What anyone may do with the files | The author |

Review states, in order of trust:

| State | Meaning | Rule enforced by the validator |
|---|---|---|
| `draft` | Written, not checked | none |
| `educator_review_required` | Prepared for an educator, not yet seen | none |
| `research_verified` | Checked against the primary text of every cited source | Every cited source must have `retrieval: primary_text_read` |
| `educator_reviewed` | A named educator reviewed it | A history entry with reviewer, role and date |
| `approved` | The content owner accepted it for teaching | Same as above |

A pack can never claim a higher status than the outcomes it targets. The demo pack and the curriculum are `educator_review_required`. **Nothing here is educator reviewed or approved.**

## Sources

Each source records: title, issuing authority, document number, date, URL, the date it was researched, an explicit **interpretation**, and `retrieval`:

- `primary_text_read`: the project read the official text.
- `identified_text_not_retrieved`: the document and its identifiers are confirmed but its text could not be read.
- `secondary_only`: known only from citations in other publications.

At the time of writing no source is `primary_text_read` (see `PHASE_08_REPORT.md`). That is why no outcome can be `research_verified`, and why numeric requirements (reading speed, dictation length) are not encoded.

## Using the tools

```powershell
cd packages/learning_core
dart run learning_core:validate_curriculum ../../content/curricula/vn.literacy.app
dart run learning_core:validate_content ../../content/packs/demo_original        # finds the curriculum by itself
dart run learning_core:curriculum_report ../../content/curricula/vn.literacy.app ../../content/packs/demo_original --out ../../docs/COVERAGE_REPORT.md
```

`validate_content` looks for `content/curricula/<alignment.curriculum>` next to `content/packs`. Use `--curriculum DIR` to point elsewhere. If a pack declares alignment and no curriculum can be found, the validator warns (`alignment.unchecked`) instead of silently passing.

## Versioning and compatibility

- Pack and curriculum schemas are versioned (`schemaVersion`, both currently 1). Fields added later are optional, so older packs still load; a test strips the new fields from the demo pack and checks that it still validates.
- A breaking change raises `schemaVersion`. The loader refuses versions it does not know, with a clear message.
- A pack records the curriculum version it was written against. A mismatch is a warning.
- Outcome ids are permanent. Retire an outcome by marking it in `notes`, never by reusing the id.

See ADR-0010 and ADR-0011.

## Limits

- Coverage means a pack **names** an outcome and, for `practised`, has an exercise tagged with it. It does not measure teaching quality.
- Outcome wording is the project's own. Only the stage and strand structure, and the document identifiers, come from the cited documents.
- The curriculum model does not yet drive the app UI. The app shows the draft status in the Parent area only.
