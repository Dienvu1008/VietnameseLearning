import 'package:flutter/material.dart';

/// The bordered writing area shared by every ink surface: a faint model letter
/// and/or a tracing guide under whatever the surface draws as [child].
class InkFrame extends StatelessWidget {
  const InkFrame({
    super.key,
    required this.child,
    this.guide = const [],
    this.ghostText,
    this.semanticLabel,
  });

  final Widget child;
  final List<List<(double, double)>> guide;
  final String? ghostText;
  final String? semanticLabel;

  /// Width / height of every writing area, so guides (0..1) look the same everywhere.
  static const double aspectRatio = 1.4;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: semanticLabel,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: scheme.outline, width: 3),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(21),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (ghostText != null)
                  LayoutBuilder(
                    builder: (context, c) => Center(
                      child: Text(
                        ghostText!,
                        style: TextStyle(
                          fontSize: c.maxHeight * 0.6,
                          color: scheme.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                if (guide.isNotEmpty)
                  CustomPaint(
                    painter: GuidePainter(guide, scheme.outlineVariant),
                  ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GuidePainter extends CustomPainter {
  GuidePainter(this.guide, this.color);

  final List<List<(double, double)>> guide;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final stroke in guide) {
      if (stroke.isEmpty) continue;
      final path = Path()
        ..moveTo(stroke.first.$1 * size.width, stroke.first.$2 * size.height);
      for (final p in stroke.skip(1)) {
        path.lineTo(p.$1 * size.width, p.$2 * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(GuidePainter old) =>
      old.guide != guide || old.color != color;
}
