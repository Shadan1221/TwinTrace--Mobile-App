import 'dart:ui';
import '../../../core/engine/geometry.dart';
import '../../../core/engine/path_command.dart';
import 'touch_zone.dart';

class BoardProjection {
  final Rect boardRect;

  const BoardProjection(this.boardRect);

  Rect get leftHalfRect => Rect.fromLTWH(
        boardRect.left,
        boardRect.top,
        boardRect.width / 2.0,
        boardRect.height,
      );

  Rect get rightHalfRect => Rect.fromLTWH(
        boardRect.center.dx,
        boardRect.top,
        boardRect.width / 2.0,
        boardRect.height,
      );

  Rect halfRectFor(TouchZone zone) => zone.isLeft ? leftHalfRect : rightHalfRect;

  Offset virtualToScreen(Vec2 virtual, TouchZone zone) {
    final rect = halfRectFor(zone);
    final sx = rect.left + (virtual.x / 1000.0) * rect.width;
    final sy = rect.top + (virtual.y / 1000.0) * rect.height;
    return Offset(sx, sy);
  }

  Vec2 screenToVirtual(Offset screen, TouchZone zone) {
    final rect = halfRectFor(zone);
    if (rect.width <= 0 || rect.height <= 0) return Vec2.zero;
    final vx = ((screen.dx - rect.left) / rect.width) * 1000.0;
    final vy = ((screen.dy - rect.top) / rect.height) * 1000.0;
    return Vec2(vx, vy);
  }

  Path commandsToFlutterPath(List<PathCommand> commands, TouchZone zone) {
    final rect = halfRectFor(zone);
    final path = Path();
    for (final cmd in commands) {
      switch (cmd) {
        case MoveTo(:final to):
          path.moveTo(
            rect.left + (to.x / 1000.0) * rect.width,
            rect.top + (to.y / 1000.0) * rect.height,
          );
        case LineTo(:final to):
          path.lineTo(
            rect.left + (to.x / 1000.0) * rect.width,
            rect.top + (to.y / 1000.0) * rect.height,
          );
        case CubicTo(:final cp1, :final cp2, :final to):
          path.cubicTo(
            rect.left + (cp1.x / 1000.0) * rect.width,
            rect.top + (cp1.y / 1000.0) * rect.height,
            rect.left + (cp2.x / 1000.0) * rect.width,
            rect.top + (cp2.y / 1000.0) * rect.height,
            rect.left + (to.x / 1000.0) * rect.width,
            rect.top + (to.y / 1000.0) * rect.height,
          );
        case QuadTo(:final cp, :final to):
          path.quadraticBezierTo(
            rect.left + (cp.x / 1000.0) * rect.width,
            rect.top + (cp.y / 1000.0) * rect.height,
            rect.left + (to.x / 1000.0) * rect.width,
            rect.top + (to.y / 1000.0) * rect.height,
          );
      }
    }
    return path;
  }
}

