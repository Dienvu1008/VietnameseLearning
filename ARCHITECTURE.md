# Architecture

## 1. Goals and constraints

- Flutter/Dart app for Android and Windows, offline-first.
- One learning engine for two modes (Pre-school, Grade 1). Modes differ by configuration, exercise difficulty, guidance level and content progression, not by code forks.
- Content is data. No textbook-specific rule is coded into an engine.
- Domain logic does not import Flutter. Platform capabilities (audio, microphone, speech, storage) are reached through ports.
- Child privacy: minimal data, local processing, no uploads without explicit authorisation.

## 2. Environment findings (Phase 00)

| Item | Finding |
|---|---|
| Toolchain | Flutter 3.47.2 / Dart 3.13.2, Android SDK 36, Visual Studio 2026 Community, Chrome, Edge. `flutter doctor`: no issues |
| Devices | Windows desktop only. No Android device or emulator was attached, so Android is build-verified, not run |
| Existing project | None for Vietnamese Learning. The workspace folder was empty. A separate repository `VietnameseLearning` was created |
| Sketch | `D:\Workspace\Sketch` (public `Dienvu1008/Sketch`, Apache-2.0). Packages `sketch_engine` (pure Dart) and `sketch_flutter` (renderer, `SketchCanvas`, `SketchEditorController`). Its S5-0 contract requires git dependencies pinned to a full commit hash. Not modified by this project |

## 3. Module map

```
app (lib/)                       Flutter UI, navigation, platform adapters, Drift storage
  │
  ├── learning_core (pure Dart)  content, validation, timeline, exercise, progress, reading, ports
  │       └── phonics_engine     Vietnamese Unicode, tones, syllable structure, spans
  └── lib/handwriting            InkSurface contract; built-in canvas; Sketch adapter
```

Requested module names map to code as follows. Only the pieces that earn their own package are separate packages.

| Requested module | Where it lives | Why |
|---|---|---|
| `phonics_engine`, `syllable_engine` | package `phonics_engine` | Reusable by other apps, tested alone, no dependencies |
| `lesson_engine`, `exercise_engine`, `animation_engine`, `progress_engine`, `assessment_engine`, `media_engine` (content) | package `learning_core`, one folder each | Share the content model. Splitting would add cross-package churn without isolation benefit |
| `audio_engine`, `speech_engine` | ports in `learning_core/ports`, implementations in `lib/platform` | The domain needs the contract; plugins stay in the app |
| `handwriting_engine` | ink model and trace check in `learning_core/exercise`; canvas and Sketch adapter in `lib/handwriting` | Drawing is UI. Sketch is reached through one adapter |

### Dependency rules

1. `phonics_engine` depends on nothing.
2. `learning_core` depends on `phonics_engine` and `crypto`. No Flutter, no `dart:ui`. `dart:io` is only in `learning_core_io.dart`.
3. The app depends on both. Packages never depend on the app.
4. Widgets never talk to plugins directly; they use ports from `learning_core/ports`.

## 4. Phonics model

A written Vietnamese syllable is stored as components, not as a string:

`Syllable { onset, medial, nucleus, coda, tone, casing }` with lowercase, toneless, precomposed letters.

- **Orthography** is produced by `Syllable.render(style)`, which places the tone mark. Two conventions exist (`hòa`/`hoà`); `ToneMarkStyle` selects one and the parser accepts both.
- **Spans** (`spans()`) map each part (`onset`, `medial`, `nucleus`, `coda`, `rhyme`, `tone`, `syllable`) to character ranges in the rendered text. Animations target parts by name, never by index.
- **Phonological structure**: only spelling-equivalence classes are provided (`c/k/qu`, `g/gh`, `ng/ngh`, `iê/yê/ia/ya`). No IPA is stored because realisation varies by dialect and the project has no verified source for a single standard.
- **Validation** covers inventory of finals per nucleus, medial/nucleus combinations, `c/k`, `g/gh`, `ng/ngh` spelling, tone restrictions on p/t/c/ch finals, tone-mark placement and NFC.
- **Unicode**: Dart has no NFC. `normalizeVietnamese` composes the closed set of Vietnamese vowel combinations. Content must be NFC; the validator rejects anything else.

The rhyme inventory is permissive and orthographic. It is tested on a corpus of common words and is **not** an official list. See ADR-0004.

## 5. Teaching sequences and the animation timeline

```
SequenceDef (JSON) ──resolve against Word──▶ Timeline ──▶ TimelineController ──▶ UI
        │                                        ▲               ▲
   steps or generator                     step ranges      tick(dt) or syncToAudio(pos)
```

- `SequenceDef` is data: explicit steps (targets + optional duration, `atMs` marker, audio clip) or a generator (`parts: [onset, rhyme, ...]`). The same data feeds any widget.
- `buildTimeline` resolves targets to character ranges and computes start times. Step length comes from, in order: explicit `durationMs`, audio clip length, a default. With one recording per sequence, `atMs` markers position the steps inside it.
- `TimelineController` is a pure state machine (`idle/playing/paused/completed`) with `play`, `pause`, `restart`, `seekToStep`, `next`, `previous`, `setSpeed`. Time is injected through `tick(ms)` (Flutter ticker) or `syncToAudio(ms)` (audio position stream), so there are no fixed `Future.delayed` waits when audio is available.
- `appearance`: `reveal` (text appears progressively) or `highlight` (all text visible, current part emphasised).

## 6. Content packs

See [docs/CONTENT_PACK_FORMAT.md](docs/CONTENT_PACK_FORMAT.md). A pack is a directory (or Flutter asset folder) with `manifest.json`, a lexicon, sequences, exercises, readings and lessons. `ContentSource` abstracts where bytes come from (Flutter assets, directory, memory). `validatePack` runs the same checks in the CLI, in CI and in tests.

## 7. Storage

| Concern | Store | Notes |
|---|---|---|
| Learners, attempts, lesson progress, settings, recording metadata | SQLite via Drift (`lib/data`) behind repository interfaces from `learning_core` | Append-only attempts. Schema versioned with tested migrations |
| Content packs | Flutter assets (bundled) now; app documents directory for downloaded packs later | Verified by checksums |
| Audio recordings | Files under the app documents directory, metadata in SQLite | Local only. Deletable per recording and per learner |

Repository interfaces (`LearnerRepository`, `ProgressRepository`, `SettingsRepository`, `RecordingRepository`) have in-memory implementations used in domain tests. A synchronising implementation can replace the Drift one without touching the domain. No cloud service is used. See ADR-0003.

## 8. Progress and mastery

Attempts (one per practised item per submitted answer) are the only source of truth. `MasteryCalculator` derives `SkillState` (`unseen`, `learning`, `practicing`, `mastered`) from them with a `MasteryPolicy`: minimum attempts, recency-weighted and difficulty-weighted accuracy over a window, a hint-free success streak, and success on at least two distinct days. Lesson completion is tracked separately (`LessonProgress`) and never implies mastery. `ProgressService` also produces weak-skill and due-review recommendations and emits domain events.

Events (`lesson_completed`, `exercise_completed`, `skill_progressed`, `reading_activity_completed`) go through `LearningEventSink`. Nothing in this repository depends on a listener. A future `PlayfulLearningKit` adapter can subscribe.

## 9. Audio, recording and speech

- `AudioPlayerPort` plays pack assets or files, with position stream for marker sync, rate control and pause/seek.
- Recorded human audio is the primary source. `TextToSpeechPort` is a fallback used only when an item has no recording, and the UI labels it as a computer voice.
- `AudioRecorderPort` handles permission, start/stop and typed failures (`RecordingFailure`).
- `SpeechRecognizerPort` is optional. The default is `NoSpeechRecognizer`. A provider must declare whether audio stays on the device; providers that upload audio need explicit parental consent.
- `ReadingAssessor` aligns a transcript with the expected text and reports exact words, tone-only differences, missing and extra words. It measures **what a recogniser wrote**, not pronunciation, and its results are marked experimental. Without a recogniser the child listens to the model, records, replays and self-assesses.

## 10. Handwriting and Sketch

`learning_core` defines `InkStroke`/`InkPoint` in normalised 0..1 coordinates and a `TraceAssessor` (geometry only: coverage and precision against a guide). The app defines an `InkSurface` contract (strokes in, undo, clear, change notifications). Two implementations are planned:

1. A built-in lightweight canvas (always available, used by tests).
2. `SketchInkSurface`, adapting `sketch_flutter` (`SketchEditorController`, `SketchCanvas`) per Sketch's S5-0 contract: git dependency pinned to a full commit hash, no copied source.

Exercise logic never imports Sketch. The adapter ships in the MVP as an opt-in choice in the parent area; it is verified with simulated pointer events only (see ADR-0006 and RELEASE_READINESS.md).

## 11. UI

Material 3, large touch targets (≥ 56 dp for primary actions), minimal text, icon + audio for instructions, no timers, no loss states, no streaks. Layout adapts to compact (phone), medium (tablet) and expanded (Windows) widths. Navigation: mode selection → lesson map → lesson player (learn → practise → read) → summary. A parent area (behind a simple arithmetic gate) shows progress, recordings and data deletion.

## 12. Testing pyramid

See [docs/TESTING.md](docs/TESTING.md).

## 13. Out of scope

Collectibles/gamification (`PlayfulLearningKit`), cloud sync, accounts, analytics, authoring GUI, acoustic pronunciation or tone scoring.
