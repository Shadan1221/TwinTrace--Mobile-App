import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/core/engine/geometry.dart';
import 'package:twintrace/core/engine/path_command.dart';
import 'package:twintrace/core/engine/path_sampler.dart';

void main() {
  group('PathSampler Tests', () {
    test('Samples straight lines into parameterized polyline', () {
      final commands = [
        const MoveTo(Vec2(100, 100)),
        const LineTo(Vec2(200, 100)),
      ];

      final polyline = PathSampler.sample(commands, stepSize: 10.0);
      expect(polyline.points.isNotEmpty, isTrue);
      expect(polyline.totalLength, closeTo(100.0, 1e-4));
      expect(polyline.points.first.point, const Vec2(100, 100));
      expect(polyline.points.last.point, const Vec2(200, 100));
    });

    test('Samples cubic Bézier curve with continuous arc lengths', () {
      final commands = [
        const MoveTo(Vec2(0, 0)),
        const CubicTo(
          cp1: Vec2(0, 50),
          cp2: Vec2(100, 50),
          to: Vec2(100, 0),
        ),
      ];

      final polyline = PathSampler.sample(commands, stepSize: 5.0);
      expect(polyline.points.length, greaterThan(15));
      expect(polyline.totalLength, greaterThan(100.0));
      expect(polyline.points.first.t, 0.0);
      expect(polyline.points.last.t, closeTo(1.0, 1e-4));
    });
  });
}

