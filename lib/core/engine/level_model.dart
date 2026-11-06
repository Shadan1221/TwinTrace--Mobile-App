import 'geometry.dart';
import 'path_command.dart';
import 'path_sampler.dart';

enum LevelMode {
  mirror,
  parallel;

  static LevelMode fromString(String val) =>
      val == 'parallel' ? LevelMode.parallel : LevelMode.mirror;
}

enum TolerancePreset {
  easy(1.30, 'Easy'),
  normal(1.00, 'Normal'),
  hard(0.75, 'Hard');

  final double multiplier;
  final String label;
  const TolerancePreset(this.multiplier, this.label);
}

class LevelData {
  final int id;
  final int pack;
  final String title;
  final int stars;
  final LevelMode mode;
  final int rounds;
  final double tolerance; // e.g. 0.045
  final List<PathCommand> leftCommands;
  final List<PathCommand> rightCommands;

  LevelData({
    required this.id,
    required this.pack,
    required this.title,
    this.stars = 1,
    this.mode = LevelMode.mirror,
    this.rounds = 3,
    this.tolerance = 0.045,
    required this.leftCommands,
    List<PathCommand>? rightCommands,
  }) : rightCommands = rightCommands ?? _deriveRightCommands(leftCommands, mode);

  static List<PathCommand> _deriveRightCommands(
    List<PathCommand> left,
    LevelMode mode,
  ) {
    if (mode == LevelMode.parallel) {
      return left;
    }
    // Mirror horizontally (x' = 1000 - x)
    return left.map((cmd) => cmd.mirror(width: 1000.0)).toList();
  }

  Vec2 get leftStartDot {
    if (leftCommands.isEmpty) return const Vec2(500, 200);
    final first = leftCommands.first;
    return switch (first) {
      MoveTo(:final to) => to,
      _ => const Vec2(500, 200),
    };
  }

  Vec2 get leftEndDot {
    if (leftCommands.isEmpty) return const Vec2(500, 800);
    final last = leftCommands.last;
    return switch (last) {
      MoveTo(:final to) => to,
      LineTo(:final to) => to,
      QuadTo(:final to) => to,
      CubicTo(:final to) => to,
    };
  }

  Vec2 get rightStartDot {
    if (rightCommands.isEmpty) return const Vec2(500, 200);
    final first = rightCommands.first;
    return switch (first) {
      MoveTo(:final to) => to,
      _ => const Vec2(500, 200),
    };
  }

  Vec2 get rightEndDot {
    if (rightCommands.isEmpty) return const Vec2(500, 800);
    final last = rightCommands.last;
    return switch (last) {
      MoveTo(:final to) => to,
      LineTo(:final to) => to,
      QuadTo(:final to) => to,
      CubicTo(:final to) => to,
    };
  }

  ArcLengthPolyline get leftPolyline => PathSampler.sample(leftCommands);
  ArcLengthPolyline get rightPolyline => PathSampler.sample(rightCommands);

  Map<String, dynamic> toJson() => {
        'id': id,
        'pack': pack,
        'title': title,
        'stars': stars,
        'mode': mode.name,
        'rounds': rounds,
        'tolerance': tolerance,
        'left': leftCommands.map((c) => c.toJson()).toList(),
      };

  factory LevelData.fromJson(Map<String, dynamic> json) {
    final leftList = (json['left'] as List<dynamic>)
        .map((e) => PathCommand.fromJson(e as Map<String, dynamic>))
        .toList();

    return LevelData(
      id: json['id'] as int,
      pack: json['pack'] as int,
      title: json['title'] as String? ?? 'Level ${json['id']}',
      stars: json['stars'] as int? ?? 1,
      mode: LevelMode.fromString(json['mode'] as String? ?? 'mirror'),
      rounds: json['rounds'] as int? ?? 3,
      tolerance: (json['tolerance'] as num?)?.toDouble() ?? 0.045,
      leftCommands: leftList,
    );
  }
}
