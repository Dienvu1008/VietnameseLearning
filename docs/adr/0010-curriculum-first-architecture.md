# ADR-0010: Curriculum-first architecture

Status: Accepted

## Context
The textbook series is undecided and textbook content is copyrighted. What learners must achieve changes more slowly than any textbook, and preschool and Grade 1 differ in kind, not only in difficulty.

## Decision
- A **curriculum** (`content/curricula/<id>/curriculum.json`) states stages, domains, strands and learning outcomes with prerequisites, knowledge units, assessment criteria and cited sources. It contains no lessons.
- A **content pack** references outcome ids from lessons (per mode) and exercises, and declares an `alignment` block.
- `learning_core` loads and validates curricula (`loadCurriculum`, `validateCurriculum`) and computes coverage (`buildCoverage`). Pure Dart, no Flutter.
- Preschool and Grade 1 are separate stages with separate outcomes. A pack cannot cite a Grade 1 outcome from a preschool lesson (validated).
- Outcome wording is the project's own working objective. The sources justify the structure, not the sentences, until a primary text is read.

## Consequences
- A textbook pack can be added later and measured against the same outcomes.
- Gaps are visible (coverage report) rather than implied.
- The cost is a second set of files to keep consistent; the validators and CI check it.
- Alternative rejected: encoding lessons directly as the curriculum (ties the engine to one source).