import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';
import 'package:sketch_engine/sketch_engine.dart' as se;
import 'package:sketch_flutter/sketch_flutter.dart';

import 'ink_frame.dart';
import 'ink_surface.dart';

/// Adapter: writes with the Sketch engine's pen (pressure-aware stroke outline,
/// stylus and finger arbitration) and reports the result as plain [InkStroke]s.
///
/// This is the only file that imports Sketch. Exercises see [InkSurface] only.
/// Only the freehand pen is exposed: no toolbar, shapes, text or zoom controls.
///
/// Status (see PROJECT_STATUS.md): works with simulated touch, mouse and stylus
/// events in widget tests. Real stylus and touch behaviour is not hardware
/// verified, and Sketch's own reports list device behaviour as unvalidated. The
/// app therefore uses the built-in canvas unless a parent chooses this one.
class SketchInkController extends InkSurfaceController {
  // Children write with a finger until a stylus appears; after that touches are palm-rejected.
  SketchInkController()
    : editor = SketchEditorController(
        arbitration: const se.ArbitrationConfig(touchDrawsWhenNoPen: true),
      ) {
    editor.addListener(_onEditor);
  }

  final SketchEditorController editor;

  Size _viewport = Size.zero;
  final Map<String, List<InkPoint>> _captured = {};
  final List<String> _order = [];

  /// Called by the canvas whenever its size is known.
  void setViewportSize(Size size) => _viewport = size;

  @override
  List<InkStroke> get strokes => [
    for (final id in _order)
      if (_captured[id] != null) InkStroke(List.unmodifiable(_captured[id]!)),
  ];

  @override
  bool get canUndo => editor.canUndo;

  @override
  void undo() => editor.undo();

  @override
  void clear() {
    editor.load(SketchEditorController.newDocument());
    _captured.clear();
    _order.clear();
    notifyListeners();
  }

  /// Converts new Sketch strokes into normalised points at the moment they are
  /// committed, using the view of that moment, so later zooming cannot skew them.
  void _onEditor() {
    final present = <String>{};
    for (final e in editor.scene.elements.values) {
      if (e is! se.InkStrokeElement) continue;
      present.add(e.id);
      if (_captured.containsKey(e.id)) continue;
      final points = _normalise(e);
      if (points.isEmpty) continue;
      _captured[e.id] = points;
      _order.add(e.id);
    }
    _captured.removeWhere((id, _) => !present.contains(id));
    _order.removeWhere((id) => !present.contains(id));
    notifyListeners();
  }

  List<InkPoint> _normalise(se.InkStrokeElement e) {
    if (_viewport.isEmpty) return const [];
    final affine = e.frame.toAffine();
    final view = editor.view;
    final out = <InkPoint>[];
    final t0 = e.ink.length == 0 ? 0 : e.ink.t[0];
    for (var i = 0; i < e.ink.length; i++) {
      final (dx, dy) = affine.apply(
        e.ink.x[i] * e.scaleX,
        e.ink.y[i] * e.scaleY,
      );
      final (sx, sy) = view.toScreen(dx, dy);
      out.add(
        InkPoint(
          (sx / _viewport.width).clamp(0.0, 1.0),
          (sy / _viewport.height).clamp(0.0, 1.0),
          t: ((e.ink.t[i] - t0) / 1000).round(),
          pressure: e.ink.pressureAt(i),
        ),
      );
    }
    return out;
  }

  @override
  void dispose() {
    editor.removeListener(_onEditor);
    editor.dispose();
    super.dispose();
  }
}

class SketchInkSurface implements InkSurface {
  SketchInkSurface() : _controller = SketchInkController();

  final SketchInkController _controller;

  @override
  InkSurfaceController get controller => _controller;

  @override
  Widget buildCanvas(
    BuildContext context, {
    List<List<(double, double)>> guide = const [],
    String? ghostText,
    String? semanticLabel,
  }) {
    return InkFrame(
      guide: guide,
      ghostText: ghostText,
      semanticLabel: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _controller.setViewportSize(
            Size(constraints.maxWidth, constraints.maxHeight),
          );
          return SketchCanvas(
            key: const ValueKey('sketch-canvas'),
            controller: _controller.editor,
            background: Colors.transparent,
            autofocus: false,
          );
        },
      ),
    );
  }

  @override
  void dispose() => _controller.dispose();
}
