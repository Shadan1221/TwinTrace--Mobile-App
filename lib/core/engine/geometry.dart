import 'dart:math' as math;

/// Immutable 2D Vector in pure Dart (0 Flutter dependencies)
class Vec2 {
  final double x;
  final double y;

  const Vec2(this.x, this.y);

  static const Vec2 zero = Vec2(0, 0);

  Vec2 operator +(Vec2 other) => Vec2(x + other.x, y + other.y);
  Vec2 operator -(Vec2 other) => Vec2(x - other.x, y - other.y);
  Vec2 operator *(double scalar) => Vec2(x * scalar, y * scalar);
  Vec2 operator /(double scalar) => Vec2(x / scalar, y / scalar);

  double dot(Vec2 other) => x * other.x + y * other.y;
  double cross(Vec2 other) => x * other.y - y * other.x;

  double get lengthSquared => x * x + y * y;
  double get length => math.sqrt(lengthSquared);

  double distanceTo(Vec2 other) => (this - other).length;
  double distanceSquaredTo(Vec2 other) => (this - other).lengthSquared;

  Vec2 normalized() {
    final l = length;
    return l == 0 ? Vec2.zero : this / l;
  }

  static Vec2 lerp(Vec2 a, Vec2 b, double t) {
    return Vec2(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Vec2 &&
          runtimeType == other.runtimeType &&
          (x - other.x).abs() < 1e-6 &&
          (y - other.y).abs() < 1e-6;

  @override
  int get hashCode => Object.hash(x.roundToDouble(), y.roundToDouble());

  @override
  String toString() => 'Vec2(${x.toStringAsFixed(1)}, ${y.toStringAsFixed(1)})';
}

/// A point along an arc-length-parameterized polyline
class PolylinePoint {
  final Vec2 point;
  final double cumulativeLength;
  final double t; // Normalized arc-length parameter in [0.0, 1.0]

  const PolylinePoint({
    required this.point,
    required this.cumulativeLength,
    required this.t,
  });
}

/// Result of projecting an ink sample onto an ArcLengthPolyline
class ProjectionResult {
  final Vec2 closestPoint;
  final double distance;
  final double t; // Projected progress in [0.0, 1.0]
  final int segmentIndex;

  const ProjectionResult({
    required this.closestPoint,
    required this.distance,
    required this.t,
    required this.segmentIndex,
  });
}

/// An arc-length parameterized polyline for smooth forward-tracking
class ArcLengthPolyline {
  final List<PolylinePoint> points;
  final double totalLength;

  ArcLengthPolyline._({required this.points, required this.totalLength});

  factory ArcLengthPolyline.fromPoints(List<Vec2> rawPoints) {
    if (rawPoints.isEmpty) {
      return ArcLengthPolyline._(points: const [], totalLength: 0.0);
    }
    if (rawPoints.length == 1) {
      return ArcLengthPolyline._(
        points: [PolylinePoint(point: rawPoints.first, cumulativeLength: 0.0, t: 0.0)],
        totalLength: 0.0,
      );
    }

    final List<double> cumulative = [0.0];
    double total = 0.0;
    for (int i = 1; i < rawPoints.length; i++) {
      total += rawPoints[i].distanceTo(rawPoints[i - 1]);
      cumulative.add(total);
    }

    final polylinePoints = <PolylinePoint>[];
    for (int i = 0; i < rawPoints.length; i++) {
      final t = total > 0 ? (cumulative[i] / total).clamp(0.0, 1.0) : 0.0;
      polylinePoints.add(
        PolylinePoint(
          point: rawPoints[i],
          cumulativeLength: cumulative[i],
          t: t,
        ),
      );
    }

    return ArcLengthPolyline._(points: polylinePoints, totalLength: total);
  }

  /// Projects a query point onto this polyline with an optional forward search window [minT, maxT]
  ProjectionResult project(Vec2 query, {double minT = 0.0, double maxWindow = 0.35}) {
    if (points.isEmpty) {
      return ProjectionResult(
        closestPoint: query,
        distance: 0.0,
        t: 0.0,
        segmentIndex: 0,
      );
    }
    if (points.length == 1) {
      return ProjectionResult(
        closestPoint: points.first.point,
        distance: query.distanceTo(points.first.point),
        t: 0.0,
        segmentIndex: 0,
      );
    }

    final double allowedMaxT = (minT + maxWindow).clamp(0.0, 1.0);

    double minDistanceSq = double.infinity;
    Vec2 bestPoint = points.first.point;
    double bestT = minT;
    int bestSegment = 0;

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];

      // Window pruning: skip segments completely outside [minT - 0.05, allowedMaxT]
      if (p1.t < (minT - 0.08) || p0.t > (allowedMaxT + 0.08)) {
        continue;
      }

      final v = p1.point - p0.point;
      final segLenSq = v.lengthSquared;

      double segFraction = 0.0;
      if (segLenSq > 1e-8) {
        final u = query - p0.point;
        segFraction = (u.dot(v) / segLenSq).clamp(0.0, 1.0);
      }

      final projection = Vec2.lerp(p0.point, p1.point, segFraction);
      final distSq = query.distanceSquaredTo(projection);

      if (distSq < minDistanceSq) {
        minDistanceSq = distSq;
        bestPoint = projection;
        final segLength = p1.cumulativeLength - p0.cumulativeLength;
        final projCumulative = p0.cumulativeLength + (segLength * segFraction);
        bestT = totalLength > 0 ? (projCumulative / totalLength).clamp(0.0, 1.0) : 0.0;
        bestSegment = i;
      }
    }

    return ProjectionResult(
      closestPoint: bestPoint,
      distance: math.sqrt(minDistanceSq),
      t: bestT,
      segmentIndex: bestSegment,
    );
  }
}

