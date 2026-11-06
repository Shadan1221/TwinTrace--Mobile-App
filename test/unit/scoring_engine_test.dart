import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/core/engine/scoring_engine.dart';

void main() {
  group('ScoringEngine Tests', () {
    test('Calculates 3 stars for high accuracy and high sync', () {
      final engine = ScoringEngine();

      // Perfectly synced progress samples
      for (double p = 0.0; p <= 1.0; p += 0.1) {
        engine.recordSyncSample(p, p + 0.02); // 2% delta
      }

      final score = engine.evaluate(leftAccuracy: 0.90, rightAccuracy: 0.92);

      expect(score.accuracy, closeTo(0.91, 1e-4));
      expect(score.syncScore, greaterThan(0.90));
      expect(score.stars, 3);
    });

    test('Calculates 2 stars for moderate accuracy and sync', () {
      final engine = ScoringEngine();

      // Moderate sync samples (15% delta)
      for (double p = 0.0; p <= 1.0; p += 0.1) {
        engine.recordSyncSample(p, p + 0.20);
      }

      final score = engine.evaluate(leftAccuracy: 0.70, rightAccuracy: 0.72);
      expect(score.stars, 2);
    });

    test('Always awards minimum 1 star even on low accuracy/sync', () {
      final engine = ScoringEngine();

      for (double p = 0.0; p <= 1.0; p += 0.1) {
        engine.recordSyncSample(p, 0.0); // Completely asynchronous
      }

      final score = engine.evaluate(leftAccuracy: 0.30, rightAccuracy: 0.20);
      expect(score.stars, 1);
    });
  });
}

