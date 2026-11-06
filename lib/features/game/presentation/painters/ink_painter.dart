import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';
import 'ink_notifier.dart';

class InkPainter extends CustomPainter {
  final InkNotifier notifier;

  InkPainter({required this.notifier}) : super(repaint: notifier);

  static final Paint _leftPaint = Paint()
    ..color = AppColors.leftPrimary
    ..style = PaintingStyle.stroke
    ..strokeWidth = 10.0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static final Paint _leftOffTrackPaint = Paint()
    ..color = AppColors.leftPrimary.withAlpha(120)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 8.0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static final Paint _rightPaint = Paint()
    ..color = AppColors.rightPrimary
    ..style = PaintingStyle.stroke
    ..strokeWidth = 10.0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static final Paint _rightOffTrackPaint = Paint()
    ..color = AppColors.rightPrimary.withAlpha(120)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 8.0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    _drawStrokes(canvas, notifier.leftStrokes, _leftPaint, _leftOffTrackPaint);
    _drawStrokes(canvas, notifier.rightStrokes, _rightPaint, _rightOffTrackPaint);
  }

  void _drawStrokes(
    Canvas canvas,
    List<List<InkPoint>> strokes,
    Paint normalPaint,
    Paint offTrackPaint,
  ) {
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        final p = stroke.first;
        canvas.drawCircle(
          p.position,
          normalPaint.strokeWidth / 2,
          p.onTrack ? normalPaint : offTrackPaint,
        );
        continue;
      }

      // Draw segments smoothly
      final path = Path();
      path.moveTo(stroke.first.position.dx, stroke.first.position.dy);

      for (int i = 1; i < stroke.length; i++) {
        final prev = stroke[i - 1].position;
        final curr = stroke[i].position;
        // Midpoint quadratic smoothing
        final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
        path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
      }
      path.lineTo(stroke.last.position.dx, stroke.last.position.dy);

      final isOffTrack = stroke.any((p) => !p.onTrack);
      canvas.drawPath(path, isOffTrack ? offTrackPaint : normalPaint);
    }
  }

  @override
  bool shouldRepaint(covariant InkPainter oldDelegate) => false;
}

