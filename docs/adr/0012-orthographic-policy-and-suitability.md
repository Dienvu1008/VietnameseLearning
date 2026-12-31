# ADR-0012: Orthographic policy and teaching-suitability flags

Status: Accepted. Awaiting educator confirmation (PHONICS_EDUCATIONAL_REVIEW.md).

## Decision
- The parser stays deterministic and is the only authority for syllable structure. No AI or statistical component is used.
- Valid, common, suitable and textbook-specific are four separate questions. The parser answers the first.
- `reviewPoints` (in `phonics_engine`) lists the rules that encode a teaching or orthographic choice. `suitabilityNotes(syllable)` says which a syllable depends on. The validator prints one summary warning (`pedagogy.review`) per pack.
- Tone-mark placement (modern or traditional) is a per-pack display setting; both forms are accepted as input. The project does not claim that an authority mandates either.

## Consequences
A change in an educator's answer changes data or one rule, with a visible list of affected words.