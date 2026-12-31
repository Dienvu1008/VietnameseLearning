# Phonics engine: educational review

Package `packages/phonics_engine`. Reviewed by the project authors on 2026-12-31. **No educator has reviewed it.**

The engine answers three different questions. Keeping them apart is the point of this review.

| Question | Example | Answered by |
|---|---|---|
| Is it a **linguistically valid** written syllable? | `hoà`, `kẹo` yes; `kcàt` no | `parseSyllable` and its inventory |
| Is it **common vocabulary**? | `cá` yes; `séc` marginal | Not answered. No frequency data is used |
| Is it a **suitable teaching example**, in this order? | `quả` before `ba`? | Not answered. `suitabilityNotes` only flags which review points a syllable depends on |
| Does it follow a **textbook convention**? | Splitting `hoa` into h + oa | Not answered. Conventions differ by series |

"Accepted by the parser" therefore means only the first row.

## What the engine does

- Stores a syllable as `onset`, `medial`, `nucleus`, `coda`, `tone`, `casing` in lower-case, toneless, NFC letters. Text is rendered from these, never stored.
- Normalises decomposed Unicode (the Dart core has no NFC) for the closed set of Vietnamese vowels. It rejects other combining marks.
- Enforces: allowed finals per vowel (rhyme inventory), medial/vowel combinations, `c`/`k`/`q`, `g`/`gh`, `ng`/`ngh` spelling, the sắc/nặng restriction on syllables ending in p, t, c, ch, and tone-mark placement in either convention.
- Exposes spelling-equivalence classes (`c`/`k`/`qu`) and no IPA.

Test evidence: 81 tests, including 189 common words that must parse (`phonics_test.dart`) and flags checked in `pedagogy_test.dart`.

## Orthographic policy (the project's choices, not claims of authority)

1. **Tone mark on `oa`, `oe`, `uy` without a final consonant**: both `hòa`/`hoà` and `thủy`/`thuỷ` are accepted when reading content. When displaying, the pack's `toneMarkStyle` decides (default `modern`). The project did not find, and does not claim, an official ruling that makes one mandatory. Educators should choose per target school or textbook (Q2).
2. **Unicode**: content is NFC. Typed answers are normalised to NFC before comparison, so input methods that send decomposed text still work.
3. **`đ` is not `d`**, and tones are significant in answers. A missing tone gives the specific feedback "check the tone mark" and is not counted correct.
4. **Case**: ignored in answers unless an exercise says otherwise.
5. **Spelling-variant words** (`y`/`i`) are accepted in either spelling; the engine does not judge usage.

## Review points

`reviewPoints` in `phonics_engine` is the machine-readable list. The pack validator prints a one-line summary of which points a pack depends on. Current list:

| Id | Topic | Current behaviour | Question for the educator |
|---|---|---|---|
| `tone-placement` | Tone on oa/oe/uy, open syllables | Both conventions parse; display by pack setting | Which convention for the target use? |
| `medial-analysis` | Glide o/u stored as a medial; rhyme includes it | `hoa` = h + o + a | Are oa, oe, uy, uyê taught as rhyme units, or as separate steps? |
| `gi-digraph` | `gi` as one initial | `giá` = gi + á; `gì` = g + ì; `giếng` = g + iê + ng | How is `gi` taught when `i` is also the vowel? |
| `qu-onset` | `qu` as one initial | `quả` = qu + ả | Is `qu` taught as one unit? |
| `c-k-q-spelling` | `c`, `k`, `q` for one sound | Rules enforced, `k` only before i, e, ê, y | In what order, and is `kẹo` suitable early? |
| `open-closed-diphthong` | ia/ua/ưa vs iê/uô/ươ | Open without final, closed with final | One sound with two spellings, or separate rhymes? |
| `loan-or-rare-rhyme` | e+c, e+ng, initial p accepted | Words such as séc, xẻng, pin parse | Should they ever appear in Grade 1 content? |
| `inventory-permissive` | The rhyme list is permissive | Tuned on a corpus, not on an authoritative list | Supply or confirm an authoritative list |
| `y-versus-i` | y and i | Both accepted | Which spelling for Sino-Vietnamese words? |

## Known gaps and how they fail

- `oo` (xoong, soóc) and `uu`, and foreign-looking onsets (`z`, `w`, `f`, `j`): rejected as invalid. Names and loan words in reading text only give warnings.
- Tone placement for rarely used vowel groups beyond those tested is by rule, not by a list.
- The parser accepts some combinations that may not occur in Vietnamese (the inventory is permissive). It is therefore **not** a spelling checker for arbitrary text.
- Regional pronunciation, stress and phoneme-level analysis are out of scope.

## Why this design is safe for a first pilot

A wrong rule can only affect content that depends on it, and the dependency is visible: `suitabilityNotes` lists the review points per syllable, and the validator summarises them for every pack. A new pack for a different textbook can change `toneMarkStyle` and its own sequences without changing the engine. The deterministic parser is the single authority for syllable structure; no AI or heuristic is involved.

## What an educator should do

1. Read the table above and answer the questions (or tell us the rule is fine).
2. Provide an authoritative list of rhymes for the target programme, if there is one. The inventory can then be tightened and tested against it.
3. Confirm or replace the demo words used as examples.
