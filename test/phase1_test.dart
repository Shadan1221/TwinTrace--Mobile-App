import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/features/game/domain/touch_zone.dart';
import 'package:twintrace/features/game/presentation/dual_canvas_widget.dart';
import 'package:twintrace/features/game/presentation/game_screen.dart';
import 'package:twintrace/features/game/presentation/painters/ink_notifier.dart';

void main() {
  group('InkNotifier Unit Tests', () {
    test('Left and right strokes operate independently', () {
      final notifier = InkNotifier();

      // Start left stroke
      notifier.startStroke(TouchZone.left, const Offset(100, 200));
      expect(notifier.isLeftActive, isTrue);
      expect(notifier.isRightActive, isFalse);
      expect(notifier.leftStrokes.length, 1);
      expect(notifier.rightStrokes.length, 0);

      // Start right stroke simultaneously
      notifier.startStroke(TouchZone.right, const Offset(600, 200));
      expect(notifier.isLeftActive, isTrue);
      expect(notifier.isRightActive, isTrue);
      expect(notifier.rightStrokes.length, 1);

      // Append points
      notifier.appendPoint(TouchZone.left, const Offset(110, 210));
      notifier.appendPoint(TouchZone.right, const Offset(590, 210));

      expect(notifier.leftStrokes.first.length, 2);
      expect(notifier.rightStrokes.first.length, 2);

      // End left stroke; right remains active
      notifier.endStroke(TouchZone.left);
      expect(notifier.isLeftActive, isFalse);
      expect(notifier.isRightActive, isTrue);

      // Clear all
      notifier.clear();
      expect(notifier.leftStrokes.isEmpty, isTrue);
      expect(notifier.rightStrokes.isEmpty, isTrue);
      expect(notifier.isRightActive, isFalse);
    });
  });

  group('DualCanvasWidget Multi-Touch Tests', () {
    testWidgets('Independent two-pointer tracking and palm rejection', (tester) async {
      final notifier = InkNotifier();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: DualCanvasWidget(inkNotifier: notifier),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(DualCanvasWidget));
      final leftPoint = Offset(center.dx - 150, center.dy);
      final rightPoint = Offset(center.dx + 150, center.dy);

      // Pointer 1 down on Left
      final gesture1 = await tester.createGesture(pointer: 1, kind: PointerDeviceKind.touch);
      await gesture1.down(leftPoint);
      expect(notifier.isLeftActive, isTrue);
      expect(notifier.leftStrokes.length, 1);

      // Pointer 2 down on Right
      final gesture2 = await tester.createGesture(pointer: 2, kind: PointerDeviceKind.touch);
      await gesture2.down(rightPoint);
      expect(notifier.isRightActive, isTrue);
      expect(notifier.rightStrokes.length, 1);

      // Pointer 3 down on Left (Extra pointer on left side should be rejected)
      final gesture3 = await tester.createGesture(pointer: 3, kind: PointerDeviceKind.touch);
      await gesture3.down(Offset(center.dx - 100, center.dy));
      // Left strokes should STILL be 1, not 2
      expect(notifier.leftStrokes.length, 1);

      // Clean up gestures
      await gesture1.up();
      await gesture2.up();
      await gesture3.up();
    });

    testWidgets('GameScreen smoke test and Quick Erase button', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: GameScreen(),
          ),
        ),
      );

      expect(find.textContaining('Level 1'), findsOneWidget);
      expect(find.text('Round 1 / 3'), findsOneWidget);
      expect(find.text('Quick Erase'), findsOneWidget);

      await tester.tap(find.text('Quick Erase'));
      await tester.pump();
    });
  });
}
