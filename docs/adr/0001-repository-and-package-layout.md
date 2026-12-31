# ADR-0001: Separate repository, three Dart packages plus the app

Status: Accepted

## Context
No Vietnamese Learning project existed. The brief asks for modular code but warns against packages created only to increase the count.

## Decision
- A new repository, `VietnameseLearning`, holds everything. Nothing in LifeFlow, Sketch, Language Knowledge Platform or GuitarInspireAI is modified.
- Packages: `phonics_engine` (pure Dart, no dependencies), `learning_core` (pure Dart: content, timeline, exercise, progress, reading, ports) and the Flutter app at the repository root.
- Packages are referenced by path. They are not published (`publish_to: none`).

## Consequences
- Each package is testable with `dart test` without a device.
- The domain is shared by both learning modes.
- Splitting `learning_core` later is possible because folders already follow module boundaries.
- Alternatives rejected: eleven packages (one per requested module) add dependency edges without isolation gains; a single app package prevents reuse of the phonics engine.