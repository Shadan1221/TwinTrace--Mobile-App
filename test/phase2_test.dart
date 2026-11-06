import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/core/engine/geometry.dart';
import 'package:twintrace/core/engine/level_model.dart';
import 'package:twintrace/features/game/domain/board_projection.dart';
import 'package:twintrace/features/game/domain/touch_zone.dart';
import 'package:twintrace/features/game/presentation/dual_canvas_widget.dart';
import 'package:twintrace/features/game/presentation/game_screen.dart';
import 'package:twintrace/features/game/presentation/painters/ink_notifier.dart';
import 'package:twintrace/features/levels/data/level_definitions.dart';

void main() {
  group('Phase 2 Integration & Projection Tests', () {
    test('Initial levels are properly defined and mirrored', () {
      final levels = LevelDefinitions.getInitialLevels();
      expect(levels.length, 60);

      for (final lvl in levels) {
        expect(lvl.leftCommands.isNotEmpty, isTrue);
        expect(lvl.rightCommands.isNotEmpty, isTrue);
        expect(lvl.rounds, 3);

        // Check mirror relationship for mirror-mode levels
        if (lvl.mode == LevelMode.mirror) {
          // Left start x + right start x == 1000
          expect((lvl.leftStartDot.x + lvl.rightStartDot.x).round(), 1000);
          expect(lvl.leftStartDot.y, lvl.rightStartDot.y);
          expect((lvl.leftEndDot.x + lvl.rightEndDot.x).round(), 1000);
          expect(lvl.leftEndDot.y, lvl.rightEndDot.y);
        }
      }
    });

    test('BoardProjection correctly maps virtual to screen and back', () {
      const boardRect = Rect.fromLTWH(100, 50, 800, 400);
      const projection = BoardProjection(boardRect);

      // Left half is [100, 50, 400, 400]
      expect(projection.leftHalfRect, const Rect.fromLTWH(100, 50, 400, 400));
      // Right half is [500, 50, 400, 400]
      expect(projection.rightHalfRect, const Rect.fromLTWH(500, 50, 400, 400));

      // Virtual (500, 500) on left -> screen (300, 250)
      final leftScreen = projection.virtualToScreen(const Vec2(500, 500), TouchZone.left);
      expect(leftScreen, const Offset(300, 250));

      final backToVirtual = projection.screenToVirtual(leftScreen, TouchZone.left);
      expect((backToVirtual.x - 500).abs() < 0.001, isTrue);
      expect((backToVirtual.y - 500).abs() < 0.001, isTrue);
    });

    testWidgets('DualCanvasWidget integrates LevelData and triggers tracker progress',
        (tester) async {
      final notifier = InkNotifier();
      final level = LevelDefinitions.getInitialLevels().first;

      double leftProgress = 0.0;
      double rightProgress = 0.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: DualCanvasWidget(
                inkNotifier: notifier,
                level: level,
                onProgress: (zone, progress, onTrack, completed) {
                  if (zone.isLeft) {
                    leftProgress = progress;
                  } else {
                    rightProgress = progress;
                  }
                },
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final state = tester.state<DualCanvasWidgetState>(find.byType(DualCanvasWidget));
      expect(state.leftTracker, isNotNull);
      expect(state.rightTracker, isNotNull);
      expect(state.leftTracker!.isCompleted, isFalse);

      // Start gesture at left start dot
      final center = tester.getCenter(find.byType(DualCanvasWidget));
      final gesture = await tester.createGesture(pointer: 1, kind: PointerDeviceKind.touch);
      await gesture.down(Offset(center.dx - 150, center.dy));
      await tester.pump();

      expect(notifier.isLeftActive, isTrue);
      expect(leftProgress >= 0.0, isTrue);
      expect(rightProgress >= 0.0, isTrue);
      await gesture.up();
    });

    testWidgets('GameScreen renders level title and allows level navigation',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: GameScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check level 1 title
      expect(find.text('Level 1: Gentle Arch'), findsOneWidget);
      expect(find.text('Round 1 / 3'), findsOneWidget);

      // Tap Next Level button
      await tester.tap(find.byTooltip('Next Level'));
      await tester.pumpAndSettle();

      expect(find.text('Level 2: Rainbow Dome'), findsOneWidget);

      // Tap Previous Level button
      await tester.tap(find.byTooltip('Previous Level'));
      await tester.pumpAndSettle();

      expect(find.text('Level 1: Gentle Arch'), findsOneWidget);
    });
  });
}
