# ADR-0011: Alignment and review status are separate from `official`

Status: Accepted

## Context
`curriculum.official` in the pack manifest means the rights holder authorised the content (for example as a textbook). Reusing it to mean "educationally approved" would let a false claim pass.

## Decision
- `curriculum.official` is unchanged and keeps its meaning.
- A new optional `alignment` block records the curriculum id and version and a `review` record.
- Review states: `draft`, `educator_review_required`, `research_verified`, `educator_reviewed`, `approved`.
- The validator enforces honesty: `educator_reviewed` and `approved` need a history entry with reviewer, role and date; `research_verified` needs every cited source to have `retrieval: primary_text_read`; a pack cannot be reviewed above its outcomes.
- `alignment` and the new `outcomes` fields are optional. `schemaVersion` stays 1 because the change is additive; older packs load and validate (tested).
- The app shows "draft" in the parent area for any pack that is not at least `educator_reviewed`.

## Consequences
Nobody can mark content reviewed without writing a name into the repository history, which is visible in a pull request.