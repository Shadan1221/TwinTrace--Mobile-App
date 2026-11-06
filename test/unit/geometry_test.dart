import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/core/engine/geometry.dart';

void main() {
  group('Vec2 Tests', () {
    test('Vector arithmetic and operators', () {
      const v1 = Vec2(10, 20);
      const v2 = Vec2(30, 40);

      expect(v1 + v2, const Vec2(40, 60));
      expect(v2 - v1, const Vec2(20, 20));
      expect(v1 * 2.0, const Vec2(20, 40));
      expect(v2 / 2.0, const Vec2(15, 20));
      expect(v1.distanceTo(const Vec2(10, 25)), 5.0);
    });

    test('Dot and cross products', () {
      const v1 = Vec2(1, 0);
      const v2 = Vec2(0, 1);
      expect(v1.dot(v2), 0.0);
      expect(v1.cross(v2), 1.0);
    });
  });

  group('ArcLengthPolyline Tests', () {
    test('Arc-length calculation on simple line segment', () {
      final polyline = ArcLengthPolyline.fromPoints([
        const Vec2(0, 0),
        const Vec2(100, 0),
        const Vec2(100, 100),
      ]);

      expect(polyline.totalLength, 200.0);
      expect(polyline.points.length, 3);
      expect(polyline.points[0].t, 0.0);
      expect(polyline.points[1].t, 0.5);
      expect(polyline.points[2].t, 1.0);
    });

    test('Project point onto segment within window', () {
      final polyline = ArcLengthPolyline.fromPoints([
        const Vec2(0, 0),
        const Vec2(100, 0),
      ]);

      // Query point at (50, 10)
      final proj = polyline.project(const Vec2(50, 10), minT: 0.0);
      expect(proj.closestPoint.x, closeTo(50.0, 1e-4));
      expect(proj.closestPoint.y, closeTo(0.0, 1e-4));
      expect(proj.distance, closeTo(10.0, 1e-4));
      expect(proj.t, closeTo(0.5, 1e-4));
    });
  });
}

