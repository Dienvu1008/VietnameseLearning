# ADR-0004: Components-based syllable model with a permissive rhyme inventory

Status: Accepted. Educational validation pending (see RISK_REGISTER R-01).

## Context
Phonics cannot be character splitting. Teaching sequences differ by textbook. Dart has no Unicode normalisation.

## Decision
- `Syllable` stores onset, medial, nucleus, coda, tone and casing as lowercase, toneless, precomposed letters. Text is rendered, not stored.
- Tone mark placement follows a selectable `ToneMarkStyle` (modern `hòa`, traditional `hoà`); both are accepted when parsing.
- Digraph onsets (`ngh`, `ng`, `nh`, `ph`, `th`, `tr`, `gh`, `gi`, `kh`, `ch`, `qu`) and codas (`ng`, `nh`, `ch`) are single units. `qu` is one onset.
- `gi` is an onset before a vowel (`giá`) and `g` + `i` otherwise (`gì`, `gìn`, `giếng` is `g` + `iê`).
- A diphthong without a final is open (`ia ua ưa ya`); with a final it is closed (`iê uô ươ yê`).
- Only spelling-equivalence classes are provided for phonological grouping. No IPA, because dialects differ.
- Validation rules are conservative-permissive and tested on a word corpus. They flag impossible rhymes and tone/final violations but are not an official inventory.
- A custom NFC composer for Vietnamese vowels replaces ICU.

## Known gaps
`oo` (`xoong`, `soóc`), `uu`, and foreign-looking onsets are unsupported and reported as invalid. Names and loan words in reading text only produce warnings.

## Consequences
Teaching sequences address parts by name (`onset`, `rhyme`, ...), so a different methodology is a data change.