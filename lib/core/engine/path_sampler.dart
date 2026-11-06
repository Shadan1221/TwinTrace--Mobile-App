import 'geometry.dart';
import 'path_command.dart';

class PathSampler {
  /// Samples a sequence of PathCommands into an arc-length parameterized polyline.
  /// Pure Dart, highly optimized, 0 allocations per-frame during tracking.
  static ArcLengthPolyline sample(
    List<PathCommand> commands, {
    double stepSize = 4.0,
  }) {
    if (commands.isEmpty) {
      return ArcLengthPolyline.fromPoints(const []);
    }

    final rawPoints = <Vec2>[];
    Vec2 currentPoint = Vec2.zero;

    for (final cmd in commands) {
      switch (cmd) {
        case MoveTo(:final to):
          currentPoint = to;
          if (rawPoints.isEmpty) {
            rawPoints.add(currentPoint);
          }
        case LineTo(:final to):
          _subdivideLine(currentPoint, to, stepSize, rawPoints);
          currentPoint = to;
        case QuadTo(:final cp, :final to):
          _subdivideQuad(currentPoint, cp, to, stepSize, rawPoints);
          currentPoint = to;
        case CubicTo(:final cp1, :final cp2, :final to):
          _subdivideCubic(currentPoint, cp1, cp2, to, stepSize, rawPoints);
          currentPoint = to;
      }
    }

    return ArcLengthPolyline.fromPoints(rawPoints);
  }

  static void _subdivideLine(Vec2 from, Vec2 to, double stepSize, List<Vec2> out) {
    final dist = from.distanceTo(to);
    if (dist <= 1e-4) return;

    final steps = (dist / stepSize).ceil().clamp(1, 1000);
    for (int i = 1; i <= steps; i++) {
      out.add(Vec2.lerp(from, to, i / steps));
    }
  }

  static void _subdivideQuad(
    Vec2 p0,
    Vec2 p1,
    Vec2 p2,
    double stepSize,
    List<Vec2> out,
  ) {
    // Approximate curve length by chord + control polygon
    final chord = p0.distanceTo(p2);
    final poly = p0.distanceTo(p1) + p1.distanceTo(p2);
    final approxLength = (chord + poly) / 2.0;
    final steps = (approxLength / stepSize).ceil().clamp(8, 1000);

    for (int i = 1; i <= steps; i++) {
      final t = i / steps;
      final invT = 1.0 - t;
      final x = (invT * invT * p0.x) + (2.0 * invT * t * p1.x) + (t * t * p2.x);
      final y = (invT * invT * p0.y) + (2.0 * invT * t * p1.y) + (t * t * p2.y);
      out.add(Vec2(x, y));
    }
  }

  static void _subdivideCubic(
    Vec2 p0,
    Vec2 p1,
    Vec2 p2,
    Vec2 p3,
    double stepSize,
    List<Vec2> out,
  ) {
    final chord = p0.distanceTo(p3);
    final poly = p0.distanceTo(p1) + p1.distanceTo(p2) + p2.distanceTo(p3);
    final approxLength = (chord + poly) / 2.0;
    final steps = (approxLength / stepSize).ceil().clamp(12, 1200);

    for (int i = 1; i <= steps; i++) {
      final t = i / steps;
      final invT = 1.0 - t;
      final x = (invT * invT * invT * p0.x) +
          (3.0 * invT * invT * t * p1.x) +
          (3.0 * invT * t * t * p2.x) +
          (t * t * t * p3.x);
      final y = (invT * invT * invT * p0.y) +
          (3.0 * invT * invT * t * p1.y) +
          (3.0 * invT * t * t * p2.y) +
          (t * t * t * p3.y);
      out.add(Vec2(x, y));
    }
  }
}

