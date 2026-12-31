import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:learning_core/learning_core.dart';

import 'ink_frame.dart';
import 'ink_surface.dart';

/// Built-in freehand canvas for touch, mouse and stylus. Light-weight and fully
/// testable; it is the default writing area.
class BasicInkController extends InkSurfaceController {
  final List<List<InkPoint>> _strokes = [];
  List<InkPoint>? _current;
  int? _activePointer;
  DateTime _strokeStart = DateTime.now();

  @override
  List<InkStroke> get strokes => [
    for (final s in _strokes) InkStroke(List.unmodifiable(s)),
  ];

  /// Strokes including the one being drawn, for painting.
  List<List<InkPoint>> get liveStrokes => _strokes;

  @override
  bool get canUndo => _strokes.isNotEmpty;

  void begin(int pointer, Offset normalized) {
    if (_activePointer != null) return; // one finger or pen at a time
    _activePointer = pointer;
    _strokeStart = DateTime.now();
    _current = [InkPoint(normalized.dx, normalized.dy)];
    _strokes.add(_current!);
    notifyListeners();
  }

  void extend(int pointer, Offset normalized) {
    if (pointer != _activePointer || _current == null) return;
    final t = DateTime.now().difference(_strokeStart).inMilliseconds;
    _current!.add(InkPoint(normalized.dx, normalized.dy, t: t));
    notifyListeners();
  }

  void end(int pointer) {
    if (pointer != _activePointer) return;
    _activePointer = null;
    _current = null;
    notifyListeners();
  }

  @override
  void undo() {
    if (_strokes.isEmpty) return;
    _strokes.removeLast();
    _activePointer = null;
    _current = null;
    notifyListeners();
  }

  @override
  void clear() {
    _strokes.clear();
    _activePointer = null;
    _current = null;
    notifyListeners();
  }
}

class BasicInkSurface implements InkSurface {
  BasicInkSurface() : _controller = BasicInkController();

  final BasicInkController _controller;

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
      child: _InkPointerLayer(controller: _controller),
    );
  }

  @override
  void dispose() => _controller.dispose();
}

class _InkPointerLayer extends StatelessWidget {
  const _InkPointerLayer({required this.controller});

  final BasicInkController controller;

  Offset _norm(Offset p, Size size) => Offset(
    (p.dx / size.width).clamp(0.0, 1.0),
    (p.dy / size.height).clamp(0.0, 1.0),
  );

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) {
            // Mouse: primary button only. Touch and stylus always draw.
            if (e.kind == PointerDeviceKind.mouse &&
                (e.buttons & kPrimaryMouseButton) == 0)
              return;
            controller.begin(e.pointer, _norm(e.localPosition, size));
          },
          onPointerMove: (e) =>
              controller.extend(e.pointer, _norm(e.localPosition, size)),
          onPointerUp: (e) => controller.end(e.pointer),
          onPointerCancel: (e) => controller.end(e.pointer),
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => CustomPaint(
              key: const ValueKey('ink-paint'),
              size: size,
              painter: _InkPainter(controller.liveStrokes, color),
            ),
          ),
        );
      },
    );
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.strokes, this.color);

  final List<List<InkPoint>> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.035
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final s in strokes) {
      if (s.isEmpty) continue;
      if (s.length == 1) {
        canvas.drawCircle(
          Offset(s.first.x * size.width, s.first.y * size.height),
          paint.strokeWidth / 2,
          Paint()
            ..color = color
            ..style = PaintingStyle.fill,
        );
        continue;
      }
      final path = Path()
        ..moveTo(s.first.x * size.width, s.first.y * size.height);
      for (final p in s.skip(1)) {
        path.lineTo(p.x * size.width, p.y * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  // The stroke lists are mutated in place, so repaint on every notification.
  @override
  bool shouldRepaint(_InkPainter old) => true;
}
