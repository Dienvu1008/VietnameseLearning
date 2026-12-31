# ADR-0006: Ink contract in the app, Sketch behind an adapter

Status: Accepted. Implemented; verified with simulated input only.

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

## Outcome

- `lib/handwriting/ink_surface.dart` defines `InkSurface` and `InkSurfaceController`. `basic_ink_surface.dart` is the default. `sketch_ink_surface.dart` is the only file that imports Sketch.
- `sketch_engine` and `sketch_flutter` are git dependencies pinned to commit `acf2472aa5c9c2fac473938d11906640878e1ce0` (Sketch's S5-0 rule). Sketch was not modified.
- The adapter uses `SketchEditorController` and `SketchCanvas` with the freehand pen only (no toolbar, shapes, text or zoom UI). It converts each committed `InkStrokeElement` into normalised `InkPoint` values using the view at the moment of commit, so later zooming cannot skew a stroke.
- Fingers draw only while no stylus has been seen (`touchDrawsWhenNoPen`). After a stylus appears Sketch rejects touches, which acts as palm rejection. That behaviour is Sketch's and is unvalidated on devices.
- A parent selects the engine in the parent area. The default stays the built-in canvas because Sketch's device behaviour is unvalidated and it adds about 3 MB to the APK (bundled Noto Sans, OFL; the license text is registered in the app).
- Verified: 6 widget tests with synthetic touch, mouse and stylus events, including a trace check through Sketch. Not verified: real stylus, pressure, palm rejection, Android performance.
