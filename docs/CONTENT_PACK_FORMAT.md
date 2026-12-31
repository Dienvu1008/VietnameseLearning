# Content pack format (schema version 1)

A pack is a directory. Paths in the manifest are relative to it. All JSON is UTF-8 without BOM. All Vietnamese text must be NFC.

## manifest.json

| Field | Meaning |
|---|---|
| `schemaVersion` | Integer. This build reads 1. A larger value is refused |
| `id`, `version` | Pack id (stable id pattern) and semantic version `x.y.z` |
| `title`, `language` | Display title; `vi` |
| `toneMarkStyle` | `modern` (`hòa`) or `traditional` (`hoà`) used for display |
| `curriculum` | `series`, `edition`, `grade` (0 pre-school, 1), `official` (true only if the rights holder authorised the pack) |
| `modes` | `preschool`, `grade1` |
| `license` | `spdx`, `holder`, `source`, `redistributable`, optional `attribution`, `notes` |
| `assets[]` | `id`, `path`, `kind` (`audio`/`image`), `sha256`, optional `mime`, `durationMs`, per-asset `license` |
| `sounds` | Feedback sounds by role: `correct`, `tryAgain`, `complete`, `tap` → audio asset id |
| `files` | `lexicon`, `sequences[]`, `exercises[]`, `readings[]`, `lessons[]` |

Ids match `^[a-z0-9]+([._-][a-z0-9]+)*$`.

## lexicon

`items[]`: `id`, `kind` (`letter`, `syllable`, `word`, `phrase`), `text`, optional `audio` (asset id), `illustration` (`image` asset id or `emoji`), `sequence` (sequence id), `meaning`.

A learnable item is also the **skill** that progress is tracked against.

## sequences

`sequences[]`: `id`, `item`, `appearance` (`reveal` or `highlight`), optional `audio` (one recording for the whole sequence), `note` (the methodology being followed), and **either**

- `steps[]`: `id`, optional `label`, `targets[]` (`{syllable, part}` or `{part}` for the whole word), optional `durationMs`, `atMs` (marker in the sequence recording) and `audio` (`{asset, startMs, endMs}`), **or**
- `generate`: `{parts: [...], finalWord, durationMs}` which creates a step per part per syllable, skipping parts a syllable does not have.

Parts: `onset`, `medial`, `nucleus`, `coda`, `rhyme` (medial + nucleus + coda), `tone` (the letter carrying the tone mark), `syllable`.

If any step has `atMs`, all must, and they must increase.

## exercises

Common: `id`, `type`, `items[]` (skills practised), `difficulty` 1..5, `prompt` (`text`, `audio`, `illustration`).

| type | fields |
|---|---|
| `multipleChoice` | `choices[]` (`id` + text/audio/illustration), `correct[]` |
| `matching` | `pairs[]` of `{left, right}` media. `pairs[i].left` belongs with `pairs[i].right` |
| `ordering` | `pieces[]` in correct order (the app shuffles) |
| `missingLetter`, `wordCompletion` | `text`, `blank {start,end}` (character range hidden), optional `choices[]` |
| `typing` | `expected`, optional `caseSensitive` |
| `handwriting` | `expected`, `writing`: `trace` (needs `guide`: strokes of `[x,y]` in 0..1) or `free` (self-checked) |

Answers compare after NFC and whitespace normalisation. Tone marks and `đ` are significant. Case is ignored unless `caseSensitive`.

## readings

`readings[]`: `id`, `title`, `kind` (`sentence`, `passage`), `items[]`, `illustration`, `sentences[]` (`id`, `text`, optional `audio`).

## lessons

One file per lesson: `id`, `order` (1..n, unique), `title`, `topic {id,title}`, `objectives[]`, `modes {preschool|grade1: {learn[], exercises[], readings[]}}`. A mode may be omitted; the lesson is then not offered in it.

## Validation

`dart run learning_core:validate_content PACK_DIR [--require-audio] [--require-images] [--no-checksums]` exits 1 on any error. Checks: JSON shape and schema version; duplicate and malformed ids; NFC and allowed characters; syllable structure and tone rules; asset existence, SHA-256 and kinds; references between entities; sequence buildability (targets, markers, durations, clip ranges); exercise definitions per type; reading sentences; lesson ordering and mode declarations; unused content (warnings).

Update checksums after editing assets: `dart run learning_core:update_checksums PACK_DIR`.

## Adding an authorised textbook pack

1. Obtain written permission covering text, images and audio, and the right to redistribute in the app.
2. Create a pack with `curriculum.series/edition` set, `official: true`, and per-asset or pack license fields reflecting the permission.
3. Record the teaching method of each sequence in `note` and validate it with an educator (see RISK_REGISTER R-01).
4. Run the validator with `--require-audio`.