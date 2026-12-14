import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:korsan_hazinesi/application/game_controller.dart';
import 'package:korsan_hazinesi/domain/generator/level_generator.dart';
import 'package:korsan_hazinesi/domain/models/game_enums.dart';
import 'package:korsan_hazinesi/domain/models/level_config.dart';
import 'package:korsan_hazinesi/domain/strategies/opponent_strategy_factory.dart';

class _FakeLevelGenerator implements LevelGenerator {
  _FakeLevelGenerator(this._levels);

  final Map<int, LevelConfig> _levels;

  @override
  LevelConfig generate(int levelNumber) {
    final config = _levels[levelNumber];
    if (config == null) {
      throw RangeError.value(levelNumber, 'levelNumber', 'Tanımsız bölüm.');
    }
    return config;
  }
}

void main() {
  group('GameController', () {
    test(
      'aynı bölümde mod değiştiğinde sandık dizilimi ve ilk başlayan taraf korunur',
      () {
        const generator = DeterministicLevelGenerator();
        final expectedLevel = generator.generate(1);

        final controller = GameController(
          levelGenerator: generator,
          strategyFactory: OpponentStrategyFactory(random: Random(42)),
          computerMoveDelay: const Duration(milliseconds: 50),
          initialLevel: 1,
          initialMode: DifficultyMode.easy,
        );
        addTearDown(controller.dispose);

        expect(controller.currentLevel, expectedLevel);
        expect(controller.state.chests, expectedLevel.chests);
        expect(controller.state.currentTurn, expectedLevel.firstTurn);

        controller.selectMode(DifficultyMode.medium);
        expect(controller.currentLevel, expectedLevel);
        expect(controller.state.difficulty, DifficultyMode.medium);
        expect(controller.state.chests, expectedLevel.chests);
        expect(controller.state.currentTurn, expectedLevel.firstTurn);
        expect(controller.state.playerScore, 0);
        expect(controller.state.computerScore, 0);

        controller.selectMode(DifficultyMode.hard);
        expect(controller.currentLevel, expectedLevel);
        expect(controller.state.difficulty, DifficultyMode.hard);
        expect(controller.state.chests, expectedLevel.chests);
        expect(controller.state.currentTurn, expectedLevel.firstTurn);
        expect(controller.state.playerScore, 0);
        expect(controller.state.computerScore, 0);
      },
    );

    test(
      'bilgisayarın ilk başladığı bölümde otomatik hamle yapar ve Zor modda lastDpExplanation dolar',
      () {
        final referenceLevel = LevelConfig(
          levelNumber: 1,
          chests: [4, 8, 1, 3],
          firstTurn: PlayerTurn.computer,
        );
        final controller = GameController(
          levelGenerator: _FakeLevelGenerator({1: referenceLevel}),
          computerMoveDelay: Duration.zero,
          initialLevel: 1,
          initialMode: DifficultyMode.hard,
        );
        addTearDown(controller.dispose);

        expect(controller.currentLevel, referenceLevel);
        expect(controller.isComputerThinking, isFalse);
        expect(controller.state.chests, [4, 8, 1]);
        expect(controller.state.computerScore, 3);
        expect(controller.state.playerScore, 0);
        expect(controller.state.currentTurn, PlayerTurn.player);

        expect(controller.canShowExplanation, isTrue);
        final explanation = controller.lastDpExplanation;
        expect(explanation, isNotNull);
        expect(explanation!.chestsBeforeMove, [4, 8, 1, 3]);
        expect(explanation.leftDiff, -2);
        expect(explanation.rightDiff, 6);
        expect(explanation.chosenEnd, ChestEnd.right);

        // Orta modda aynı başlangıç dizilimiyle sol uçtaki 4 seçilir ve açıklama olmaz.
        controller.selectMode(DifficultyMode.medium);
        expect(controller.currentLevel, referenceLevel);
        expect(controller.state.chests, [8, 1, 3]);
        expect(controller.state.computerScore, 4);
        expect(controller.lastDpExplanation, isNull);
        expect(controller.canShowExplanation, isFalse);
      },
    );

    test(
      'selectMode ve restartLevel sonrası lastDpExplanation temizlenir',
      () {
        final playerFirstLevel = LevelConfig(
          levelNumber: 1,
          chests: [5, 4, 8, 1, 3, 2],
          firstTurn: PlayerTurn.player,
        );
        final controller = GameController(
          levelGenerator: _FakeLevelGenerator({1: playerFirstLevel}),
          computerMoveDelay: Duration.zero,
          initialLevel: 1,
          initialMode: DifficultyMode.hard,
        );
        addTearDown(controller.dispose);

        expect(controller.lastDpExplanation, isNull);
        expect(controller.canShowExplanation, isFalse);

        // Oyuncu hamlesinden sonra bilgisayar Zor modda yanıtlar ve açıklama dolar.
        controller.playPlayerMove(ChestEnd.left);
        expect(controller.lastDpExplanation, isNotNull);
        expect(controller.canShowExplanation, isTrue);

        // restartLevel sonrası açıklama temizlenir ve bölüm sıfırlanır.
        controller.restartLevel();
        expect(controller.lastDpExplanation, isNull);
        expect(controller.canShowExplanation, isFalse);
        expect(controller.state.chests, playerFirstLevel.chests);
        expect(controller.state.playerScore, 0);
        expect(controller.state.computerScore, 0);
        expect(controller.state.currentTurn, PlayerTurn.player);

        // Tekrar hamle yapıp selectMode ile mod değiştirince açıklama temizlenir.
        controller.playPlayerMove(ChestEnd.right);
        expect(controller.lastDpExplanation, isNotNull);

        controller.selectMode(DifficultyMode.medium);
        expect(controller.lastDpExplanation, isNull);
        expect(controller.canShowExplanation, isFalse);
        expect(controller.state.chests, playerFirstLevel.chests);
        expect(controller.state.currentTurn, PlayerTurn.player);
      },
    );

    test(
      'gecikme sürerken mükerrer oyuncu hamlesini engeller ve hızlı bölüm değişiminde eski zamanlayıcıyı iptal eder',
      () async {
        final level1 = LevelConfig(
          levelNumber: 1,
          chests: [10, 20, 30, 40],
          firstTurn: PlayerTurn.player,
        );
        final level2 = LevelConfig(
          levelNumber: 2,
          chests: [7, 14, 21, 28],
          firstTurn: PlayerTurn.player,
        );
        final level3ComputerFirst = LevelConfig(
          levelNumber: 3,
          chests: [4, 8, 1, 3],
          firstTurn: PlayerTurn.computer,
        );

        final controller = GameController(
          levelGenerator: _FakeLevelGenerator({
            1: level1,
            2: level2,
            3: level3ComputerFirst,
          }),
          computerMoveDelay: const Duration(milliseconds: 60),
          initialLevel: 1,
          initialMode: DifficultyMode.hard,
        );
        addTearDown(controller.dispose);

        // Oyuncu sol sandığı alır -> bilgisayar düşünmeye başlar.
        controller.playPlayerMove(ChestEnd.left);
        expect(controller.isComputerThinking, isTrue);
        expect(controller.state.chests, [20, 30, 40]);
        expect(controller.state.playerScore, 10);

        // Bilgisayar düşünürken yapılan mükerrer oyuncu hamlesi yok sayılır.
        controller.playPlayerMove(ChestEnd.right);
        expect(controller.state.chests, [20, 30, 40]);
        expect(controller.state.playerScore, 10);

        // Gecikme dolmadan bölüm değiştirilir -> 1. bölümün zamanlayıcısı iptal edilmeli.
        controller.startLevel(2);
        expect(controller.isComputerThinking, isFalse);
        expect(controller.state.levelNumber, 2);
        expect(controller.state.chests, [7, 14, 21, 28]);

        // 1. bölümün eski gecikme süresinden fazlasını bekle.
        await Future<void>.delayed(const Duration(milliseconds: 150));
        expect(controller.state.levelNumber, 2);
        expect(controller.state.chests, [7, 14, 21, 28]);
        expect(controller.state.computerScore, 0);
        expect(controller.state.currentTurn, PlayerTurn.player);

        // Bilgisayarın ilk başladığı 3. bölümde gecikme sürerken mod değiştirme yarışı.
        controller.startLevel(3);
        expect(controller.isComputerThinking, isTrue);
        controller.selectMode(DifficultyMode.medium);
        expect(controller.isComputerThinking, isTrue);

        await Future<void>.delayed(const Duration(milliseconds: 150));
        // Orta mod (Greedy) [4, 8, 1, 3] dizisinde sol uçtaki 4'ü seçmiş olmalı;
        // Zor modun eski zamanlayıcısı devreye girmemiş olmalı.
        expect(controller.isComputerThinking, isFalse);
        expect(controller.state.difficulty, DifficultyMode.medium);
        expect(controller.state.chests, [8, 1, 3]);
        expect(controller.state.computerScore, 4);
        expect(controller.lastDpExplanation, isNull);
        expect(controller.canShowExplanation, isFalse);
      },
    );

    test(
      'tam oyun akışı oyuncu ve bilgisayar sırayla son sandığa kadar doğru tamamlanır',
      () {
        final referenceLevel = LevelConfig(
          levelNumber: 1,
          chests: [4, 8, 1, 3],
          firstTurn: PlayerTurn.computer,
        );
        final controller = GameController(
          levelGenerator: _FakeLevelGenerator({1: referenceLevel}),
          computerMoveDelay: Duration.zero,
          initialLevel: 1,
          initialMode: DifficultyMode.hard,
        );
        addTearDown(controller.dispose);

        // 1. Hamle (Bilgisayar - DP): [4, 8, 1, 3] -> sağdaki 3'ü alır.
        expect(controller.state.chests, [4, 8, 1]);
        expect(controller.state.computerScore, 3);
        expect(controller.state.currentTurn, PlayerTurn.player);

        // 2. Hamle (Oyuncu): soldaki 4'ü alır.
        // 3. Hamle (Bilgisayar - DP): [8, 1] -> soldaki 8'i otomatik alır.
        controller.playPlayerMove(ChestEnd.left);
        expect(controller.state.chests, [1]);
        expect(controller.state.playerScore, 4);
        expect(controller.state.computerScore, 11);
        expect(controller.state.currentTurn, PlayerTurn.player);
        expect(controller.state.isGameOver, isFalse);
        expect(controller.lastDpExplanation?.chestsBeforeMove, [8, 1]);
        expect(controller.lastDpExplanation?.chosenEnd, ChestEnd.left);

        // 4. Hamle (Oyuncu): son sandık 1'i alır -> oyun 11-5 bilgisayar galibiyetiyle biter.
        controller.playPlayerMove(ChestEnd.left);
        expect(controller.state.isGameOver, isTrue);
        expect(controller.state.chests, isEmpty);
        expect(controller.state.playerScore, 5);
        expect(controller.state.computerScore, 11);
        expect(controller.state.outcome, GameOutcome.computerWon);

        // Oyun bittikten sonra yapılan hamle çağrısı güvenle yok sayılır.
        final finishedState = controller.state;
        controller.playPlayerMove(ChestEnd.right);
        expect(controller.state, finishedState);
      },
    );

    test(
      'gerçek DeterministicLevelGenerator ile tam oyun sonuna kadar toplam altın korunur',
      () {
        final controller = GameController(
          levelGenerator: const DeterministicLevelGenerator(),
          strategyFactory: OpponentStrategyFactory(random: Random(7)),
          computerMoveDelay: Duration.zero,
          initialLevel: 5,
          initialMode: DifficultyMode.hard,
        );
        addTearDown(controller.dispose);

        final totalGold = controller.currentLevel.chests.reduce(
          (sum, gold) => sum + gold,
        );

        var safetyCounter = 0;
        while (!controller.state.isGameOver && safetyCounter < 100) {
          expect(controller.state.currentTurn, PlayerTurn.player);
          controller.playPlayerMove(
            safetyCounter.isEven ? ChestEnd.left : ChestEnd.right,
          );
          safetyCounter++;
        }

        expect(controller.state.isGameOver, isTrue);
        expect(controller.state.chests, isEmpty);
        expect(controller.state.outcome, isNotNull);
        expect(
          controller.state.playerScore + controller.state.computerScore,
          totalGold,
        );
      },
    );
  });
}
