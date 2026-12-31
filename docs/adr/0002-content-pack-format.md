# ADR-0002: JSON content packs with manifest, checksums and licenses

Status: Accepted

## Context
The textbook series is undecided and the content may not be redistributable. The engine must not depend on a source.

## Decision
- A pack is a directory with `manifest.json` (schema version, pack id and version, curriculum info, supported modes, license, asset list with SHA-256, file list) and JSON files for lexicon, sequences, exercises, readings and lessons.
- All entities have stable lowercase ASCII ids. Display text is never an identifier.
- Text must be NFC. Assets carry kind, optional duration and optional license.
- `schemaVersion` is checked first; newer versions are refused with a clear message.
- `curriculum.official` is true only for authorised packs. The validator refuses `official: true` on an original demo pack.
- `ContentSource` abstracts bytes (Flutter assets, directory, memory).
- One validator (`validatePack`) backs the CLI, CI and tests.

## Consequences
- An authorised pack can be dropped in without engine changes.
- Strictness has a cost: authors must keep checksums current (`update_checksums` tool).
- Not chosen: SQLite as the authoring format (poor diffs), YAML (extra dependency, indentation errors).