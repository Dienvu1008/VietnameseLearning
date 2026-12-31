import 'package:flutter/widgets.dart';
import 'package:learning_core/learning_core.dart';

/// Strokes captured on a writing area, in that area's normalised 0..1 space.
///
/// Exercises depend only on this contract, never on a drawing library, so the
/// built-in canvas and the Sketch-backed canvas are interchangeable.
abstract class InkSurfaceController extends ChangeNotifier {
  List<InkStroke> get strokes;
  bool get canUndo;
  bool get isEmpty => strokes.every((s) => s.isEmpty);

  /// Removes the last stroke.
  void undo();
  void clear();
}

/// One writing area (controller + widget). Create one per exercise and dispose it.
abstract class InkSurface {
  InkSurfaceController get controller;

  /// Builds the canvas. [guide] strokes (0..1) are drawn faintly underneath to
  /// be traced. [ghostText] is drawn as a faint model behind the ink.
  Widget buildCanvas(
    BuildContext context, {
    List<List<(double, double)>> guide = const [],
    String? ghostText,
    String? semanticLabel,
  });

  void dispose();
}

typedef InkSurfaceFactory = InkSurface Function();
