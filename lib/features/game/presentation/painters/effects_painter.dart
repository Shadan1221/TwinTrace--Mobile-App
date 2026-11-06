import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';
import 'ink_notifier.dart';

class EffectsPainter extends CustomPainter {
  final InkNotifier notifier;

  EffectsPainter({required this.notifier}) : super(repaint: notifier);

  static final Paint _leftHaloPaint = Paint()
    ..color = AppColors.leftGlow.withAlpha(90)
    ..style = PaintingStyle.fill;

  static final Paint _leftRingPaint = Paint()
    ..color = AppColors.leftPrimary
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;

  static final Paint _rightHaloPaint = Paint()
    ..color = AppColors.rightGlow.withAlpha(90)
    ..style = PaintingStyle.fill;

  static final Paint _rightRingPaint = Paint()
    ..color = AppColors.rightPrimary
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;

  static final Paint _spongeBodyPaint = Paint()
    ..color = AppColors.accentGold
    ..style = PaintingStyle.fill;

  static final Paint _spongeOutlinePaint = Paint()
    ..color = AppColors.accentOrange
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;

  static final Paint _bubblePaint = Paint()
    ..color = Colors.lightBlueAccent.withAlpha(140)
    ..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (notifier.isEraseMode) {
      // Draw sponge eraser visual under active scrubbing fingers
      final leftPos = notifier.leftCursor;
      if (leftPos != null && notifier.isLeftActive) {
        _drawSpongeEraser(canvas, leftPos);
      }
      final rightPos = notifier.rightCursor;
      if (rightPos != null && notifier.isRightActive) {
        _drawSpongeEraser(canvas, rightPos);
      }
      return;
    }

    // Normal drawing finger cursor/halo
    final leftCursor = notifier.leftCursor;
    if (leftCursor != null && notifier.isLeftActive) {
      canvas.drawCircle(leftCursor, 24.0, _leftHaloPaint);
      canvas.drawCircle(leftCursor, 16.0, _leftRingPaint);
    }

    final rightCursor = notifier.rightCursor;
    if (rightCursor != null && notifier.isRightActive) {
      canvas.drawCircle(rightCursor, 24.0, _rightHaloPaint);
      canvas.drawCircle(rightCursor, 16.0, _rightRingPaint);
    }
  }

  void _drawSpongeEraser(Canvas canvas, Offset center) {
    final rect = Rect.fromCenter(center: center, width: 56.0, height: 42.0);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12.0));
    canvas.drawRRect(rrect, _spongeBodyPaint);
    canvas.drawRRect(rrect, _spongeOutlinePaint);

    // Draw little bubbles/foam dots
    canvas.drawCircle(Offset(center.dx - 18, center.dy - 18), 6.0, _bubblePaint);
    canvas.drawCircle(Offset(center.dx + 20, center.dy - 14), 7.0, _bubblePaint);
    canvas.drawCircle(Offset(center.dx + 16, center.dy + 18), 5.0, _bubblePaint);
  }

  @override
  bool shouldRepaint(covariant EffectsPainter oldDelegate) => false;
}
