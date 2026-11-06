class RoundScore {
  final double accuracy; // In [0.0, 1.0]
  final double syncScore; // In [0.0, 1.0]
  final int stars; // Always 1, 2, or 3 (never 0)

  const RoundScore({
    required this.accuracy,
    required this.syncScore,
    required this.stars,
  });

  int get accuracyPercentage => (accuracy * 100).round().clamp(0, 100);
  int get syncPercentage => (syncScore * 100).round().clamp(0, 100);
}

class ScoringEngine {
  final List<double> _syncDeltas = [];

  void recordSyncSample(double leftProgress, double rightProgress) {
    final delta = (leftProgress - rightProgress).abs();
    _syncDeltas.add(delta);
  }

  RoundScore evaluate({
    required double leftAccuracy,
    required double rightAccuracy,
  }) {
    final double overallAccuracy = ((leftAccuracy + rightAccuracy) / 2.0).clamp(0.0, 1.0);

    double syncScore = 1.0;
    if (_syncDeltas.isNotEmpty) {
      final double totalDelta = _syncDeltas.fold(0.0, (sum, d) => sum + d);
      final double meanDelta = totalDelta / _syncDeltas.length;
      syncScore = (1.0 - meanDelta).clamp(0.0, 1.0);
    } else {
      // If hands never moved simultaneously, baseline sync
      syncScore = 0.50;
    }

    final int stars = calculateStars(overallAccuracy, syncScore);

    return RoundScore(
      accuracy: overallAccuracy,
      syncScore: syncScore,
      stars: stars,
    );
  }

  static int calculateStars(double accuracy, double sync) {
    if (accuracy >= 0.85 && sync >= 0.80) {
      return 3;
    } else if (accuracy >= 0.65 && sync >= 0.55) {
      return 2;
    } else {
      // Kids must never feel punished — minimum 1 star guaranteed
      return 1;
    }
  }

  void reset() {
    _syncDeltas.clear();
  }
}

