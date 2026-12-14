import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:korsan_hazinesi/domain/generator/level_generator.dart';
import 'package:korsan_hazinesi/domain/models/game_enums.dart';
import 'package:korsan_hazinesi/domain/models/game_state.dart';
import 'package:korsan_hazinesi/domain/strategies/dp_strategy.dart';
import 'package:korsan_hazinesi/domain/strategies/greedy_strategy.dart';
import 'package:korsan_hazinesi/domain/strategies/opponent_strategy_factory.dart';
import 'package:korsan_hazinesi/domain/strategies/random_strategy.dart';

void main() {
  group('DpStrategy', () {
    const dpStrategy = DpStrategy();

    group('[4, 8, 1, 3] kontrol örneği', () {
      test('ilk hamlede leftDiff = -2, rightDiff = +6 hesaplar ve sağdaki 3\'ü seçer', () {
        final choice = dpStrategy.chooseMove([4, 8, 1, 3]);
        final explanation = choice.explanation;

        expect(choice.chosenEnd, ChestEnd.right);
        expect(choice.goldValue, 3);
        expect(explanation, isNotNull);
        expect(explanation!.chestsBeforeMove, [4, 8, 1, 3]);
        expect(explanation.leftDiff, -2);
        expect(explanation.rightDiff, 6);
        expect(explanation.chosenEnd, ChestEnd.right);
      });

      test('aynı dizide GreedyStrategy sol uçtaki 4\'ü seçerken DpStrategy sağdaki 3\'ü seçer', () {
        const greedyStrategy = GreedyStrategy();
        const chests = [4, 8, 1, 3];

        final greedyChoice = greedyStrategy.chooseMove(chests);
        final dpChoice = dpStrategy.chooseMove(chests);

        expect(greedyChoice.chosenEnd, ChestEnd.left);
        expect(greedyChoice.goldValue, 4);
        expect(dpChoice.chosenEnd, ChestEnd.right);
        expect(dpChoice.goldValue, 3);
      });

      test('iki taraf da optimal oynadığında bilgisayar 11-5 kazanır', () {
        var state = GameState(
          levelNumber: 1,
          difficulty: DifficultyMode.hard,
          chests: const [4, 8, 1, 3],
          currentTurn: PlayerTurn.computer,
        );

        while (!state.isGameOver) {
          final choice = dpStrategy.chooseMove(state.chests);
          state = state.applyMove(choice.chosenEnd);
        }

        expect(state.computerScore, 11);
        expect(state.playerScore, 5);
        expect(state.computerScore - state.playerScore, 6);
        expect(state.outcome, GameOutcome.computerWon);
      });
    });

    group('sınır ve uç durumlar', () {
      test('boş sandık listesinde ArgumentError fırlatır', () {
        expect(() => dpStrategy.chooseMove([]), throwsArgumentError);
      });

      test('tek sandık [7] durumunda leftDiff = rightDiff = 7 ve ChestEnd.left döner', () {
        final choice = dpStrategy.chooseMove([7]);
        final explanation = choice.explanation;

        expect(choice.chosenEnd, ChestEnd.left);
        expect(choice.goldValue, 7);
        expect(explanation, isNotNull);
        expect(explanation!.chestsBeforeMove, [7]);
        expect(explanation.leftDiff, 7);
        expect(explanation.rightDiff, 7);
        expect(explanation.chosenEnd, ChestEnd.left);
      });

      test('iki sandık [5, 9] durumunda büyük olanı seçer ve fark +4 olur', () {
        final choice = dpStrategy.chooseMove([5, 9]);
        final explanation = choice.explanation;

        expect(choice.chosenEnd, ChestEnd.right);
        expect(choice.goldValue, 9);
        expect(explanation, isNotNull);
        expect(explanation!.chestsBeforeMove, [5, 9]);
        expect(explanation.leftDiff, -4);
        expect(explanation.rightDiff, 4);
        expect(explanation.chosenEnd, ChestEnd.right);
      });

      test('beraberlik senaryosu [5, 5] durumunda fark 0 olur ve oyun berabere biter', () {
        final firstChoice = dpStrategy.chooseMove([5, 5]);
        expect(firstChoice.chosenEnd, ChestEnd.left);
        expect(firstChoice.goldValue, 5);
        expect(firstChoice.explanation!.leftDiff, 0);
        expect(firstChoice.explanation!.rightDiff, 0);

        var state = GameState(
          levelNumber: 1,
          difficulty: DifficultyMode.hard,
          chests: const [5, 5],
          currentTurn: PlayerTurn.computer,
        );

        while (!state.isGameOver) {
          final choice = dpStrategy.chooseMove(state.chests);
          state = state.applyMove(choice.chosenEnd);
        }

        expect(state.computerScore, 5);
        expect(state.playerScore, 5);
        expect(state.outcome, GameOutcome.draw);
      });

      test('leftDiff == rightDiff eşitliğinde deterministik olarak ChestEnd.left seçer', () {
        // [2, 5, 6, 3] -> leftDiff = 0, rightDiff = 0 (sağ uç 3 > sol uç 2 olsa bile)
        // [4, 8, 1]    -> leftDiff = -3, rightDiff = -3
        const equalDiffCases = <({List<int> chests, int expectedDiff})>[
          (chests: [2, 5, 6, 3], expectedDiff: 0),
          (chests: [4, 8, 1], expectedDiff: -3),
        ];

        for (final testCase in equalDiffCases) {
          final first = dpStrategy.chooseMove(testCase.chests);
          expect(first.explanation!.leftDiff, testCase.expectedDiff);
          expect(first.explanation!.rightDiff, testCase.expectedDiff);
          expect(first.chosenEnd, ChestEnd.left);
          expect(first.goldValue, testCase.chests.first);

          for (var i = 0; i < 5; i++) {
            final repeated = dpStrategy.chooseMove(testCase.chests);
            expect(repeated, first);
          }
        }
      });
    });

    group('DpExplanationSnapshot değişmezlik ve doğruluk', () {
      test('giriş listesi sonradan değiştirilse de snapshot etkilenmez ve dışarıdan değiştirilemez', () {
        final mutableChests = [4, 8, 1, 3];
        final choice = dpStrategy.chooseMove(mutableChests);
        final snapshot = choice.explanation!;

        mutableChests[0] = 99;
        mutableChests.add(50);

        expect(snapshot.chestsBeforeMove, [4, 8, 1, 3]);
        expect(() => snapshot.chestsBeforeMove.add(10), throwsUnsupportedError);
        expect(() => snapshot.chestsBeforeMove[0] = 1, throwsUnsupportedError);
      });

      test('snapshot hamleden önceki diziyi saklar, sonraki diziyi değil', () {
        final stateBefore = GameState(
          levelNumber: 1,
          difficulty: DifficultyMode.hard,
          chests: const [4, 8, 1, 3],
          currentTurn: PlayerTurn.computer,
        );

        final choice = dpStrategy.chooseMove(stateBefore.chests);
        final stateAfter = stateBefore.applyMove(choice.chosenEnd);

        expect(choice.explanation!.chestsBeforeMove, [4, 8, 1, 3]);
        expect(stateAfter.chests, [4, 8, 1]);
      });
    });

    group('ölçek ve performans (n = 100)', () {
      test('97. bölümdeki 100 sandıklı dizide hızlı ve matematiksel olarak tutarlı karar üretir', () {
        const generator = DeterministicLevelGenerator();
        final level97 = generator.generate(97);
        expect(level97.chests.length, 100);

        final stopwatch = Stopwatch()..start();
        final initialChoice = dpStrategy.chooseMove(level97.chests);
        stopwatch.stop();

        final explanation = initialChoice.explanation;
        expect(explanation, isNotNull);
        expect(explanation!.chestsBeforeMove.length, 100);
        expect(explanation.chestsBeforeMove, level97.chests);
        expect(explanation.chosenEnd, initialChoice.chosenEnd);
        expect(
          initialChoice.goldValue,
          initialChoice.chosenEnd == ChestEnd.left
              ? level97.chests.first
              : level97.chests.last,
        );
        expect(
          initialChoice.chosenEnd,
          explanation.leftDiff >= explanation.rightDiff
              ? ChestEnd.left
              : ChestEnd.right,
        );
        expect(stopwatch.elapsedMilliseconds, lessThan(200));

        // İki taraf da optimal oynadığında nihai puan farkı başlangıç DP farkıyla
        // birebir eşleşmelidir.
        final expectedOptimalDiff = max(
          explanation.leftDiff,
          explanation.rightDiff,
        );
        var state = GameState.fromLevel(level97, DifficultyMode.hard);
        while (!state.isGameOver) {
          final choice = dpStrategy.chooseMove(state.chests);
          state = state.applyMove(choice.chosenEnd);
        }

        final actualFirstMoverDiff = level97.firstTurn == PlayerTurn.player
            ? state.playerScore - state.computerScore
            : state.computerScore - state.playerScore;

        expect(actualFirstMoverDiff, expectedOptimalDiff);
      });
    });
  });

  group('OpponentStrategyFactory', () {
    test('her DifficultyMode için doğru somut stratejiyi üretir', () {
      final factory = OpponentStrategyFactory(random: Random(7));

      expect(factory.create(DifficultyMode.easy), isA<RandomStrategy>());
      expect(factory.create(DifficultyMode.medium), isA<GreedyStrategy>());
      expect(factory.create(DifficultyMode.hard), isA<DpStrategy>());
    });

    test('enjekte edilen sabit seed RandomStrategy davranışını tekrarlanabilir kılar', () {
      final firstEasy = OpponentStrategyFactory(
        random: Random(42),
      ).create(DifficultyMode.easy);
      final secondEasy = OpponentStrategyFactory(
        random: Random(42),
      ).create(DifficultyMode.easy);

      for (var i = 0; i < 10; i++) {
        expect(
          firstEasy.chooseMove([10, 2, 3, 7]),
          secondEasy.chooseMove([10, 2, 3, 7]),
        );
      }
    });
  });
}
