import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/core/providers/storage_provider.dart';
import 'package:twintrace/core/storage/game_storage.dart';
import 'package:twintrace/features/levels/presentation/debug_preview_screen.dart';

void main() {
  testWidgets('DebugPreviewScreen renders level cards and pack filters', (tester) async {
    // Landscape resolution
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
          home: DebugPreviewScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Level Gallery (All 60 Levels)'), findsOneWidget);
    expect(find.text('All 60'), findsOneWidget);
    expect(find.text('💧 Pack 1: Gentle Waters'), findsOneWidget);
    expect(find.text('Unlock All'), findsOneWidget);

    // Filter to Pack 2
    final pack2Chip = find.text('⛰️ Pack 2: Mountains');
    expect(pack2Chip, findsOneWidget);
    await tester.tap(pack2Chip);
    await tester.pumpAndSettle();

    // Level 13 should be visible
    expect(find.text('#13'), findsOneWidget);
    expect(find.text('Mountain Ridge'), findsOneWidget);
  });
}

