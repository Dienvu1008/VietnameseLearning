# Decisions

Architecture decision records live in [docs/adr](docs/adr). Each record states context, decision and consequences. New decisions get the next number; superseded ones stay and link to their replacement.

| ADR | Title | Status |
|---|---|---|
| [0001](docs/adr/0001-repository-and-package-layout.md) | Separate repository, three Dart packages plus the app | Accepted |
| [0002](docs/adr/0002-content-pack-format.md) | JSON content packs with manifest, checksums and licenses | Accepted |
| [0003](docs/adr/0003-local-storage-with-drift.md) | SQLite through Drift behind repository interfaces | Accepted |
| [0004](docs/adr/0004-syllable-model.md) | Components-based syllable model with a permissive rhyme inventory | Accepted |
| [0005](docs/adr/0005-timeline-and-audio-sync.md) | Injected-clock timeline with audio markers | Accepted |
| [0006](docs/adr/0006-handwriting-and-sketch-adapter.md) | Ink contract in the app, Sketch behind an adapter | Accepted |
| [0007](docs/adr/0007-speech-and-recording.md) | Optional speech provider; text comparison is not pronunciation scoring | Accepted |
| [0008](docs/adr/0008-mastery-model.md) | Attempt-based mastery, lesson completion kept separate | Accepted |
| [0009](docs/adr/0009-audio-and-platform-plugins.md) | Plugin choices for audio, recording and TTS | Accepted |
| [0010](docs/adr/0010-curriculum-first-architecture.md) | Curriculum-first architecture | Accepted |
| [0011](docs/adr/0011-alignment-and-review-status.md) | Alignment and review status are separate from official | Accepted |
| [0012](docs/adr/0012-orthographic-policy-and-suitability.md) | Orthographic policy and teaching-suitability flags | Accepted, awaiting educator |
| [0013](docs/adr/0013-parent-pin.md) | Optional local parent PIN | Accepted |
| [0014](docs/adr/0014-release-signing-and-workflow.md) | Release signing, shrinking and workflow | Accepted |
