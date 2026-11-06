import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/core/engine/geometry.dart';
import 'package:twintrace/core/engine/path_command.dart';
import 'package:twintrace/core/engine/path_sampler.dart';
import 'package:twintrace/core/engine/trace_tracker.dart';

void main() {
  group('TraceTracker Tests', () {
    late ArcLengthPolyline polyline;
    const start = Vec2(100, 500);
    const end = Vec2(900, 500);

    setUp(() {
      final commands = [
        const MoveTo(start),
        const LineTo(end),
      ];
      polyline = PathSampler.sample(commands, stepSize: 10.0);
    });

    test('Progress moves monotonically forward and detects completion', () {
      final tracker = TraceTracker(
        polyline: polyline,
        startDot: start,
        endDot: end,
        tolerance: 40.0,
      );

      // Touch down at start
      expect(tracker.onTouchDown(start), isTrue);
      expect(tracker.onTrack, isTrue);
      expect(tracker.progress, 0.0);

      // Move along path forward to halfway (x = 500)
      tracker.onTouchMove(const Vec2(300, 505));
      tracker.onTouchMove(const Vec2(500, 498));
      expect(tracker.onTrack, isTrue);
      expect(tracker.progress, closeTo(0.5, 0.05));

      // Attempt backward scrub to x = 200 (Progress must remain >= 0.5)
      tracker.onTouchMove(const Vec2(200, 500));
      expect(tracker.progress, greaterThanOrEqualTo(0.5));

      // Continue to end
      tracker.onTouchMove(const Vec2(700, 500));
      tracker.onTouchMove(const Vec2(890, 502));
      tracker.onTouchMove(end);

      expect(tracker.progress, 1.0);
      expect(tracker.isCompleted, isTrue);
    });

    test('Off-track detection when deviating outside tolerance', () {
      final tracker = TraceTracker(
        polyline: polyline,
        startDot: start,
        endDot: end,
        tolerance: 40.0,
      );

      tracker.onTouchDown(start);
      // Move way off path to y = 800 (path is at y = 500)
      tracker.onTouchMove(const Vec2(300, 800));
      expect(tracker.onTrack, isFalse);
      expect(tracker.distanceFromPath, greaterThan(250.0));
    });

    test('Mid-path lift and resume recovery', () {
      final tracker = TraceTracker(
        polyline: polyline,
        startDot: start,
        endDot: end,
        tolerance: 40.0,
        resumeRadius: 60.0,
      );

      tracker.onTouchDown(start);
      tracker.onTouchMove(const Vec2(400, 500));
      expect(tracker.progress, closeTo(0.375, 0.05));

      // Finger lifts
      tracker.onTouchUp();
      expect(tracker.isTracing, isFalse);

      // Resume near last valid point (410, 505)
      final resumed = tracker.onTouchDown(const Vec2(410, 505));
      expect(resumed, isTrue);
      expect(tracker.isTracing, isTrue);
      expect(tracker.onTrack, isTrue);
    });
  });
}

