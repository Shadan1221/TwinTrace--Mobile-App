import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/core/engine/geometry.dart';
import 'package:twintrace/core/engine/level_model.dart';
import 'package:twintrace/core/engine/path_command.dart';
import 'package:twintrace/core/engine/scoring_engine.dart';
import 'package:twintrace/core/providers/storage_provider.dart';
import 'package:twintrace/core/storage/game_storage.dart';
import 'package:twintrace/features/game/domain/touch_zone.dart';
import 'package:twintrace/features/game/presentation/painters/ink_notifier.dart';
import 'package:twintrace/features/game/presentation/result_screen.dart';
import 'package:twintrace/features/home/presentation/home_screen.dart';
import 'package:twintrace/features/levels/presentation/level_select_screen.dart';
import 'package:twintrace/features/parents/presentation/parents_screen.dart';

void main() {
  group('Phase 4 Storage, Navigation & Erase Tests', () {
    test('GameStorage inMemory correctly tracks level stars and unlocks', () async {
      final storage = GameStorage.inMemory();

      // Initially level 1 is unlocked, pack 1 is unlocked
      expect(storage.isLevelUnlocked(1), isTrue);
      expect(storage.isPackUnlocked(1), isTrue);
      expect(storage.isPackUnlocked(2), isFalse);

      // Save 3 stars for Level 1
      await storage.saveLevelProgress(
        const LevelProgress(levelId: 1, stars: 3, accuracyPercentage: 95, syncPercentage: 92),
      );
      expect(storage.getStarsForLevel(1), 3);
      expect(storage.isLevelUnlocked(2), isTrue);

      // Parental unlock unlocks all levels
      await storage.setAllUnlocked(true);
      expect(storage.isLevelUnlocked(55), isTrue);
      expect(storage.isPackUnlocked(5), isTrue);

      // Reset progress
      await storage.resetAllProgress();
      expect(storage.isAllUnlocked(), isFalse);
      expect(storage.getStarsForLevel(1), 0);
    });

    test('InkNotifier Erase Mode scrubs points and computes percentage', () {
      final notifier = InkNotifier();

      // Draw initial ink points
      notifier.startStroke(TouchZone.left, const Offset(100, 100));
      notifier.appendPoint(TouchZone.left, const Offset(105, 105));
      notifier.appendPoint(TouchZone.left, const Offset(110, 110));
      notifier.appendPoint(TouchZone.left, const Offset(115, 115));
      notifier.endStroke(TouchZone.left);

      expect(notifier.leftStrokes.first.length, 4);

      // Enter Erase Mode
      notifier.startEraseMode();
      expect(notifier.isEraseMode, isTrue);

      // Scrub near the first two points
      final p1 = notifier.scrubAt(TouchZone.left, const Offset(102, 102), eraserRadius: 10.0);
      expect(p1 > 0.0, isTrue);

      // Scrub remaining points
      final p2 = notifier.scrubAt(TouchZone.left, const Offset(112, 112), eraserRadius: 50.0);
      expect(p2 >= 0.95, isTrue);
    });

    testWidgets('HomeScreen renders Play and Levels buttons', (tester) async {
      final storage = GameStorage.inMemory();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storageProvider.overrideWithValue(storage),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('PLAY'), findsOneWidget);
      expect(find.text('LEVELS'), findsOneWidget);
      expect(find.text('Parents'), findsOneWidget);
      expect(find.text('0 / 180'), findsOneWidget);
    });

    testWidgets('LevelSelectScreen renders packs and level grid', (tester) async {
      final storage = GameStorage.inMemory();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storageProvider.overrideWithValue(storage),
          ],
          child: const MaterialApp(
            home: LevelSelectScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Select Level'), findsOneWidget);
      expect(find.text('Gentle Waters'), findsOneWidget);
      expect(find.text('Mountain Climbers'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('ResultScreen renders 3 stars and action buttons', (tester) async {
      final testLevel = LevelData(
        id: 1,
        pack: 1,
        title: 'Arch Test',
        leftCommands: [const MoveTo(Vec2(500, 200)), const LineTo(Vec2(500, 800))],
      );

      const testScore = RoundScore(
        accuracy: 0.92,
        syncScore: 0.88,
        stars: 3,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ResultScreen(
            level: testLevel,
            score: testScore,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Level 1 Completed!'), findsOneWidget);
      expect(find.text('Next Level'), findsOneWidget);
      expect(find.text('Replay'), findsOneWidget);
      expect(find.text('Levels'), findsOneWidget);
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('88%'), findsOneWidget);
    });

    testWidgets('ParentsScreen renders settings and controls', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = GameStorage.inMemory();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storageProvider.overrideWithValue(storage),
          ],
          child: const MaterialApp(
            home: ParentsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Parents Zone'), findsOneWidget);
      expect(find.text('Tracing Tolerance'), findsOneWidget);
      expect(find.text('Unlock All 60 Levels'), findsOneWidget);
      expect(find.text('Reset All Progress'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
    });
  });
}

