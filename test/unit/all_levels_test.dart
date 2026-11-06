import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/core/engine/level_model.dart';
import 'package:twintrace/features/levels/data/level_definitions.dart';

void main() {
  group('LevelDefinitions 60 Levels Test Suite', () {
    final levels = LevelDefinitions.getInitialLevels();

    test('Contains exactly 60 levels', () {
      expect(levels.length, equals(60));
    });

    test('Level IDs are sequential 1 to 60', () {
      for (int i = 0; i < 60; i++) {
        expect(levels[i].id, equals(i + 1));
      }
    });

    test('Packs 1 to 5 each contain exactly 12 levels', () {
      for (int pack = 1; pack <= 5; pack++) {
        final packLevels = levels.where((l) => l.pack == pack).toList();
        expect(packLevels.length, equals(12), reason: 'Pack $pack must have 12 levels');
        for (final l in packLevels) {
          expect(l.stars, equals(pack), reason: 'Pack $pack levels should have $pack stars');
        }
      }
    });

    test('All levels have valid polylines, start dots, and bounds', () {
      for (final level in levels) {
        expect(level.title.trim().isNotEmpty, isTrue, reason: 'Level ${level.id} title empty');
        expect(level.leftCommands.isNotEmpty, isTrue, reason: 'Level ${level.id} commands empty');
        expect(level.rightCommands.isNotEmpty, isTrue, reason: 'Level ${level.id} right commands empty');

        final leftPoly = level.leftPolyline;
        final rightPoly = level.rightPolyline;

        expect(leftPoly.points.length, greaterThan(10),
            reason: 'Level ${level.id} left polyline too few points');
        expect(rightPoly.points.length, greaterThan(10),
            reason: 'Level ${level.id} right polyline too few points');

        expect(leftPoly.totalLength, greaterThan(100.0),
            reason: 'Level ${level.id} left polyline too short');
        expect(rightPoly.totalLength, greaterThan(100.0),
            reason: 'Level ${level.id} right polyline too short');

        // Verify start & end dots
        expect(level.leftStartDot.x, inInclusiveRange(0.0, 1000.0));
        expect(level.leftStartDot.y, inInclusiveRange(0.0, 1000.0));
        expect(level.leftEndDot.x, inInclusiveRange(0.0, 1000.0));
        expect(level.leftEndDot.y, inInclusiveRange(0.0, 1000.0));

        // In mirror mode, right dot X must be 1000 - left dot X
        if (level.mode == LevelMode.mirror) {
          expect(level.rightStartDot.x, closeTo(1000.0 - level.leftStartDot.x, 0.001));
          expect(level.rightStartDot.y, closeTo(level.leftStartDot.y, 0.001));
          expect(level.rightEndDot.x, closeTo(1000.0 - level.leftEndDot.x, 0.001));
          expect(level.rightEndDot.y, closeTo(level.leftEndDot.y, 0.001));
        }
      }
    });

    test('JSON serialization roundtrip works for all 60 levels', () {
      for (final level in levels) {
        final json = level.toJson();
        final reconstituted = LevelData.fromJson(json);

        expect(reconstituted.id, equals(level.id));
        expect(reconstituted.pack, equals(level.pack));
        expect(reconstituted.title, equals(level.title));
        expect(reconstituted.stars, equals(level.stars));
        expect(reconstituted.mode, equals(level.mode));
        expect(reconstituted.leftCommands.length, equals(level.leftCommands.length));
      }
    });
  });
}

