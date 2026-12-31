import 'dart:math' as math;

/// A pen sample in the writing area's own normalized space (0..1 on both axes),
/// so results do not depend on screen size or platform.
class InkPoint {
  const InkPoint(this.x, this.y, {this.t = 0, this.pressure});

  final double x;
  final double y;

  /// Milliseconds since the stroke started.
  final int t;
  final double? pressure;
}

class InkStroke {
  const InkStroke(this.points);

  final List<InkPoint> points;

  bool get isEmpty => points.isEmpty;

  double get length {
    var sum = 0.0;
    for (var i = 1; i < points.length; i++) {
      sum += _dist(points[i - 1].x, points[i - 1].y, points[i].x, points[i].y);
    }
    return sum;
  }
}

double _dist(double ax, double ay, double bx, double by) {
  final dx = ax - bx;
  final dy = ay - by;
  return math.sqrt(dx * dx + dy * dy);
}

class TraceResult {
  const TraceResult(
      {required this.coverage, required this.precision, required this.passed});

  /// Share of the guide that the child's strokes came close to (0..1).
  final double coverage;

  /// Share of the child's ink that stayed close to the guide (0..1).
  final double precision;
  final bool passed;
}

/// Checks whether a child traced a guide path.
///
/// This is geometry only. It does not recognise handwriting and says nothing
/// about letter shape beyond "did the ink follow the guide".
class TraceAssessor {
  const TraceAssessor({
    this.tolerance = 0.09,
    this.minCoverage = 0.75,
    this.minPrecision = 0.85,
    this.sampleSpacing = 0.02,
  });

  final double tolerance;
  final double minCoverage;
  final double minPrecision;
  final double sampleSpacing;

  TraceResult assess(
      List<List<(double, double)>> guide, List<InkStroke> strokes) {
    final guidePoints = <(double, double)>[];
    for (final g in guide) {
      guidePoints.addAll(_resample(g));
    }
    final inkPoints = <(double, double)>[];
    for (final s in strokes) {
      inkPoints.addAll(_resample([for (final p in s.points) (p.x, p.y)]));
    }
    if (guidePoints.isEmpty || inkPoints.isEmpty) {
      return const TraceResult(coverage: 0, precision: 0, passed: false);
    }
    final covered =
        guidePoints.where((g) => _nearest(g, inkPoints) <= tolerance).length;
    final onGuide =
        inkPoints.where((p) => _nearest(p, guidePoints) <= tolerance).length;
    final coverage = covered / guidePoints.length;
    final precision = onGuide / inkPoints.length;
    return TraceResult(
      coverage: coverage,
      precision: precision,
      passed: coverage >= minCoverage && precision >= minPrecision,
    );
  }

  double _nearest((double, double) p, List<(double, double)> points) {
    var best = double.infinity;
    for (final q in points) {
      final d = _dist(p.$1, p.$2, q.$1, q.$2);
      if (d < best) best = d;
    }
    return best;
  }

  List<(double, double)> _resample(List<(double, double)> line) {
    if (line.isEmpty) return const [];
    final out = <(double, double)>[line.first];
    for (var i = 1; i < line.length; i++) {
      final a = line[i - 1];
      final b = line[i];
      final d = _dist(a.$1, a.$2, b.$1, b.$2);
      final steps = math.max(1, (d / sampleSpacing).ceil());
      for (var k = 1; k <= steps; k++) {
        final f = k / steps;
        out.add((a.$1 + (b.$1 - a.$1) * f, a.$2 + (b.$2 - a.$2) * f));
      }
    }
    return out;
  }
}
