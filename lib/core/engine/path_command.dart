import 'geometry.dart';

sealed class PathCommand {
  const PathCommand();

  Map<String, dynamic> toJson();

  static PathCommand fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    switch (type) {
      case 'M':
        return MoveTo(
          Vec2((json['x'] as num).toDouble(), (json['y'] as num).toDouble()),
        );
      case 'L':
        return LineTo(
          Vec2((json['x'] as num).toDouble(), (json['y'] as num).toDouble()),
        );
      case 'C':
        return CubicTo(
          cp1: Vec2((json['cp1x'] as num).toDouble(), (json['cp1y'] as num).toDouble()),
          cp2: Vec2((json['cp2x'] as num).toDouble(), (json['cp2y'] as num).toDouble()),
          to: Vec2((json['x'] as num).toDouble(), (json['y'] as num).toDouble()),
        );
      case 'Q':
        return QuadTo(
          cp: Vec2((json['cpx'] as num).toDouble(), (json['cpy'] as num).toDouble()),
          to: Vec2((json['x'] as num).toDouble(), (json['y'] as num).toDouble()),
        );
      default:
        throw ArgumentError('Unknown PathCommand type: $type');
    }
  }

  PathCommand mirror({double width = 1000.0});
}

class MoveTo extends PathCommand {
  final Vec2 to;
  const MoveTo(this.to);

  @override
  Map<String, dynamic> toJson() => {'type': 'M', 'x': to.x, 'y': to.y};

  @override
  PathCommand mirror({double width = 1000.0}) {
    return MoveTo(Vec2(width - to.x, to.y));
  }

  @override
  String toString() => 'M(${to.x}, ${to.y})';
}

class LineTo extends PathCommand {
  final Vec2 to;
  const LineTo(this.to);

  @override
  Map<String, dynamic> toJson() => {'type': 'L', 'x': to.x, 'y': to.y};

  @override
  PathCommand mirror({double width = 1000.0}) {
    return LineTo(Vec2(width - to.x, to.y));
  }

  @override
  String toString() => 'L(${to.x}, ${to.y})';
}

class CubicTo extends PathCommand {
  final Vec2 cp1;
  final Vec2 cp2;
  final Vec2 to;

  const CubicTo({
    required this.cp1,
    required this.cp2,
    required this.to,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'C',
        'cp1x': cp1.x,
        'cp1y': cp1.y,
        'cp2x': cp2.x,
        'cp2y': cp2.y,
        'x': to.x,
        'y': to.y,
      };

  @override
  PathCommand mirror({double width = 1000.0}) {
    return CubicTo(
      cp1: Vec2(width - cp1.x, cp1.y),
      cp2: Vec2(width - cp2.x, cp2.y),
      to: Vec2(width - to.x, to.y),
    );
  }

  @override
  String toString() => 'C(cp1: $cp1, cp2: $cp2, to: $to)';
}

class QuadTo extends PathCommand {
  final Vec2 cp;
  final Vec2 to;

  const QuadTo({
    required this.cp,
    required this.to,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'Q',
        'cpx': cp.x,
        'cpy': cp.y,
        'x': to.x,
        'y': to.y,
      };

  @override
  PathCommand mirror({double width = 1000.0}) {
    return QuadTo(
      cp: Vec2(width - cp.x, cp.y),
      to: Vec2(width - to.x, to.y),
    );
  }

  @override
  String toString() => 'Q(cp: $cp, to: $to)';
}

