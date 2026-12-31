# ADR-0006: Ink contract in the app, Sketch behind an adapter

Status: Accepted. Integration status recorded in PROJECT_STATUS.md.

## Context
Sketch (`Dienvu1008/Sketch`, Apache-2.0) offers `sketch_engine` (scene, strokes, undo) and `sketch_flutter` (canvas, editor controller). Its S5-0 contract: git dependencies pinned to a full commit hash, no copied source, host owns persistence. Sketch is a full whiteboard (shapes, text, frames, connectors). Handwriting exercises need only freehand strokes with undo and clear.

## Decision
- Exercise logic uses `InkStroke` (normalised 0..1) and an `InkSurface` contract in the app. It never imports Sketch.
- A small built-in canvas implements the contract so exercises always work.
- A `SketchInkSurface` adapter maps `SketchEditorController` strokes to `InkStroke`. It lives in its own library so the app compiles without it if the dependency is removed.
- Sketch is pinned by commit hash. The repository is not modified.
- If the adapter cannot be verified, it is documented as not integrated.

## Consequences
Exercises evolve independently of Sketch. Sketch's heavier surface (toolbars, text, shapes) is not exposed to children.