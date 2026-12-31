# ADR-0005: Injected-clock timeline with audio markers

Status: Accepted

## Decision
- `Timeline` is an immutable list of steps with start times and character ranges. `TimelineController` is a pure state machine; time arrives through `tick(ms)` or `syncToAudio(ms)`.
- If a sequence references one recording, step `atMs` markers are positions inside it and the audio position stream drives the controller. Otherwise per-step clips or default durations apply.
- Speed changes scale ticks; for audio they set the player rate.
- Step-entered notifications cover every step passed in a long frame.

## Consequences
No `Future.delayed` chains. Tests run without a widget tree. Real marker data requires recordings that do not exist yet; the path is covered by unit tests with synthetic markers and is not hardware verified.