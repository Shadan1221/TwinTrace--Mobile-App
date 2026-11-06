import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';

class GuidePainter extends CustomPainter {
  final Rect? boardRect;
  final Path? leftGuidePath;
  final Path? rightGuidePath;
  final Offset? leftStartDot;
  final Offset? leftEndDot;
  final Offset? rightStartDot;
  final Offset? rightEndDot;

  GuidePainter({
    this.boardRect,
    this.leftGuidePath,
    this.rightGuidePath,
    this.leftStartDot,
    this.leftEndDot,
    this.rightStartDot,
    this.rightEndDot,
  });

  static final Paint _boardPaint = Paint()
    ..color = AppColors.boardSurface
    ..style = PaintingStyle.fill;

  static final Paint _boardBorderPaint = Paint()
    ..color = AppColors.boardBorder
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.0;

  static final Paint _dividerPaint = Paint()
    ..color = AppColors.divider
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  static final Paint _leftGuidePaint = Paint()
    ..color = AppColors.leftLight
    ..style = PaintingStyle.stroke
    ..strokeWidth = 12.0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static final Paint _rightGuidePaint = Paint()
    ..color = AppColors.rightLight
    ..style = PaintingStyle.stroke
    ..strokeWidth = 12.0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static final Paint _leftDotPaint = Paint()
    ..color = AppColors.leftPrimary
    ..style = PaintingStyle.fill;

  static final Paint _rightDotPaint = Paint()
    ..color = AppColors.rightPrimary
    ..style = PaintingStyle.fill;

  static final Paint _whiteDotCenter = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = boardRect ?? Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(24.0));

    // Board surface & border
    canvas.drawRRect(rrect, _boardPaint);
    canvas.drawRRect(rrect, _boardBorderPaint);

    // Center divider
    final centerX = rect.center.dx;
    _drawDashedDivider(canvas, Offset(centerX, rect.top + 16), Offset(centerX, rect.bottom - 16));

    // Draw Guide paths if provided
    if (leftGuidePath != null) {
      canvas.drawPath(leftGuidePath!, _leftGuidePaint);
    }
    if (rightGuidePath != null) {
      canvas.drawPath(rightGuidePath!, _rightGuidePaint);
    }

    // Draw Start & End dots
    if (leftStartDot != null) {
      _drawStartDot(canvas, leftStartDot!, _leftDotPaint);
    }
    if (leftEndDot != null) {
      _drawEndDot(canvas, leftEndDot!, _leftDotPaint);
    }
    if (rightStartDot != null) {
      _drawStartDot(canvas, rightStartDot!, _rightDotPaint);
    }
    if (rightEndDot != null) {
      _drawEndDot(canvas, rightEndDot!, _rightDotPaint);
    }

    // L / R indicators for color-blind accessibility
    _drawTextBadge(canvas, 'L', Offset(rect.left + 24, rect.top + 20), AppColors.leftPrimary);
    _drawTextBadge(canvas, 'R', Offset(rect.right - 24, rect.top + 20), AppColors.rightPrimary);
  }

  void _drawDashedDivider(Canvas canvas, Offset p1, Offset p2) {
    const double dashHeight = 8.0;
    const double dashSpace = 6.0;
    double currentY = p1.dy;
    final x = p1.dx;

    while (currentY < p2.dy) {
      final endY = (currentY + dashHeight).clamp(p1.dy, p2.dy);
      canvas.drawLine(Offset(x, currentY), Offset(x, endY), _dividerPaint);
      currentY += dashHeight + dashSpace;
    }
  }

  void _drawStartDot(Canvas canvas, Offset center, Paint paint) {
    // Outer pulse ring
    final ringPaint = Paint()
      ..color = paint.color.withAlpha(60)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 22.0, ringPaint);
    // Filled main dot
    canvas.drawCircle(center, 14.0, paint);
    // Inner white dot
    canvas.drawCircle(center, 5.0, _whiteDotCenter);
  }

  void _drawEndDot(Canvas canvas, Offset center, Paint paint) {
    // Target ring
    final strokePaint = Paint()
      ..color = paint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawCircle(center, 18.0, strokePaint);
    canvas.drawCircle(center, 10.0, paint);
    canvas.drawCircle(center, 4.0, _whiteDotCenter);
  }

  void _drawTextBadge(Canvas canvas, String text, Offset center, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: 'Fredoka',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final badgeRect = Rect.fromCenter(center: center, width: 32, height: 32);
    final bgPaint = Paint()
      ..color = color.withAlpha(30)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(RRect.fromRectAndRadius(badgeRect, const Radius.circular(8)), bgPaint);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant GuidePainter oldDelegate) {
    return oldDelegate.boardRect != boardRect ||
        oldDelegate.leftGuidePath != leftGuidePath ||
        oldDelegate.rightGuidePath != rightGuidePath ||
        oldDelegate.leftStartDot != leftStartDot ||
        oldDelegate.leftEndDot != leftEndDot ||
        oldDelegate.rightStartDot != rightStartDot ||
        oldDelegate.rightEndDot != rightEndDot;
  }
}

