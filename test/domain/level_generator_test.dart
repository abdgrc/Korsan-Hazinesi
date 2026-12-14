import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:korsan_hazinesi/domain/generator/level_generator.dart';
import 'package:korsan_hazinesi/domain/models/game_enums.dart';

void main() {
  const generator = DeterministicLevelGenerator();

  group('DeterministicLevelGenerator', () {
    test('kontrol noktaları için doğru sandık sayısını hesaplar', () {
      expect(DeterministicLevelGenerator.chestCountForLevel(1), 4);
      expect(DeterministicLevelGenerator.chestCountForLevel(2), 4);
      expect(DeterministicLevelGenerator.chestCountForLevel(3), 6);
      expect(DeterministicLevelGenerator.chestCountForLevel(4), 6);
      expect(DeterministicLevelGenerator.chestCountForLevel(95), 98);
      expect(DeterministicLevelGenerator.chestCountForLevel(96), 98);
      expect(DeterministicLevelGenerator.chestCountForLevel(97), 100);
      expect(DeterministicLevelGenerator.chestCountForLevel(200), 100);
    });

    test('1..200 arası tüm bölümlerde kural ve benzersizlik değişmezlerini sağlar', () {
      final firstTurns = <PlayerTurn>{};

      for (var level = 1; level <= 200; level++) {
        final expectedN = min(100, 4 + 2 * ((level - 1) ~/ 2));
        final config = generator.generate(level);

        expect(config.levelNumber, level);
        expect(config.chests.length, expectedN);
        expect(config.chests.toSet().length, expectedN);

        for (final gold in config.chests) {
          expect(gold, inInclusiveRange(1, 2 * expectedN));
        }

        expect(() => config.chests.add(999), throwsUnsupportedError);
        firstTurns.add(config.firstTurn);
      }

      // 200 bölüm boyunca her iki başlangıç tarafı da görülmelidir.
      expect(firstTurns, containsAll(PlayerTurn.values));
    });

    test('1..200 arası tüm bölümlerde sandık sırası ve ilk hamle deterministiktir', () {
      const secondGenerator = DeterministicLevelGenerator();

      for (var level = 1; level <= 200; level++) {
        final firstRun = generator.generate(level);
        final secondRun = secondGenerator.generate(level);

        expect(secondRun, firstRun);
        expect(secondRun.chests, firstRun.chests);
        expect(secondRun.firstTurn, firstRun.firstTurn);
      }
    });

    test('geçersiz bölüm numaraları için ArgumentError fırlatır', () {
      for (final invalid in [-10, -1, 0, 201, 500]) {
        expect(
          () => DeterministicLevelGenerator.chestCountForLevel(invalid),
          throwsArgumentError,
        );
        expect(() => generator.generate(invalid), throwsArgumentError);
      }
    });
  });
}
