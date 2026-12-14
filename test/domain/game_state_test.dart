import 'package:flutter_test/flutter_test.dart';
import 'package:korsan_hazinesi/domain/models/game_enums.dart';
import 'package:korsan_hazinesi/domain/models/game_state.dart';
import 'package:korsan_hazinesi/domain/models/level_config.dart';

void main() {
  group('PlayerTurn', () {
    test('yalnızca player ve computer değerlerinden oluşur ve opponent doğru döner', () {
      expect(PlayerTurn.values, [PlayerTurn.player, PlayerTurn.computer]);
      expect(PlayerTurn.player.opponent, PlayerTurn.computer);
      expect(PlayerTurn.computer.opponent, PlayerTurn.player);
    });
  });

  group('LevelConfig', () {
    test('sandık listesini dışarıdan değiştirilemez biçimde saklar', () {
      final source = [4, 8, 1, 3];
      final config = LevelConfig(
        levelNumber: 1,
        chests: source,
        firstTurn: PlayerTurn.player,
      );

      source[0] = 99;
      expect(config.chests, [4, 8, 1, 3]);
      expect(() => config.chests[0] = 50, throwsUnsupportedError);
      expect(() => config.chests.add(10), throwsUnsupportedError);
    });

    test('geçersiz argümanlarda ArgumentError fırlatır', () {
      expect(
        () => LevelConfig(
          levelNumber: 0,
          chests: [1, 2],
          firstTurn: PlayerTurn.player,
        ),
        throwsArgumentError,
      );
      expect(
        () => LevelConfig(
          levelNumber: 201,
          chests: [1, 2],
          firstTurn: PlayerTurn.player,
        ),
        throwsArgumentError,
      );
      expect(
        () => LevelConfig(
          levelNumber: 1,
          chests: [],
          firstTurn: PlayerTurn.player,
        ),
        throwsArgumentError,
      );
      expect(
        () => LevelConfig(
          levelNumber: 1,
          chests: [2, 0, 4],
          firstTurn: PlayerTurn.player,
        ),
        throwsArgumentError,
      );
      expect(
        () => LevelConfig(
          levelNumber: 1,
          chests: [3, 5, 3],
          firstTurn: PlayerTurn.player,
        ),
        throwsArgumentError,
      );
    });
  });

  group('GameState', () {
    test('fromLevel ile başlangıç durumunu doğru kurar ve chests değiştirilemez olur', () {
      final config = LevelConfig(
        levelNumber: 12,
        chests: [4, 8, 1, 3],
        firstTurn: PlayerTurn.computer,
      );
      final state = GameState.fromLevel(config, DifficultyMode.medium);

      expect(state.levelNumber, 12);
      expect(state.difficulty, DifficultyMode.medium);
      expect(state.chests, [4, 8, 1, 3]);
      expect(state.currentTurn, PlayerTurn.computer);
      expect(state.playerScore, 0);
      expect(state.computerScore, 0);
      expect(state.isGameOver, isFalse);
      expect(state.outcome, isNull);
      expect(() => state.chests.removeLast(), throwsUnsupportedError);
    });

    test('sol ve sağ hamleleri puan, sıra ve immutability koruyarak uygular', () {
      final initial = GameState(
        levelNumber: 1,
        difficulty: DifficultyMode.easy,
        chests: [4, 8, 1, 3],
        currentTurn: PlayerTurn.player,
      );

      final afterLeft = initial.applyMove(ChestEnd.left);
      // İlk durum değişmemiş olmalıdır.
      expect(initial.chests, [4, 8, 1, 3]);
      expect(initial.playerScore, 0);
      expect(initial.currentTurn, PlayerTurn.player);

      expect(afterLeft.levelNumber, 1);
      expect(afterLeft.chests, [8, 1, 3]);
      expect(afterLeft.playerScore, 4);
      expect(afterLeft.computerScore, 0);
      expect(afterLeft.currentTurn, PlayerTurn.computer);
      expect(afterLeft.isGameOver, isFalse);

      final afterRight = afterLeft.applyMove(ChestEnd.right);
      expect(afterRight.chests, [8, 1]);
      expect(afterRight.playerScore, 4);
      expect(afterRight.computerScore, 3);
      expect(afterRight.currentTurn, PlayerTurn.player);
    });

    test('oyuncu kazandığında GameOutcome.playerWon döner', () {
      final state = GameState(
        levelNumber: 1,
        difficulty: DifficultyMode.easy,
        chests: [10, 2],
        currentTurn: PlayerTurn.player,
      );

      final end = state.applyMove(ChestEnd.left).applyMove(ChestEnd.left);
      expect(end.isGameOver, isTrue);
      expect(end.playerScore, 10);
      expect(end.computerScore, 2);
      expect(end.outcome, GameOutcome.playerWon);
    });

    test('bilgisayar kazandığında GameOutcome.computerWon döner', () {
      final state = GameState(
        levelNumber: 1,
        difficulty: DifficultyMode.hard,
        chests: [4, 8, 1, 3],
        currentTurn: PlayerTurn.computer,
      );

      // Bilgisayar 3 alır -> Oyuncu 4 alır -> Bilgisayar 8 alır -> Oyuncu 1 alır (11-5).
      final end = state
          .applyMove(ChestEnd.right)
          .applyMove(ChestEnd.left)
          .applyMove(ChestEnd.left)
          .applyMove(ChestEnd.left);

      expect(end.isGameOver, isTrue);
      expect(end.computerScore, 11);
      expect(end.playerScore, 5);
      expect(end.outcome, GameOutcome.computerWon);
    });

    test('puanlar eşit bittiğinde GameOutcome.draw döner', () {
      final state = GameState(
        levelNumber: 1,
        difficulty: DifficultyMode.medium,
        chests: [5, 2, 1, 4],
        currentTurn: PlayerTurn.player,
      );

      // Oyuncu 5 -> Bilgisayar 4 -> Oyuncu 1 -> Bilgisayar 2 (6-6).
      final end = state
          .applyMove(ChestEnd.left)
          .applyMove(ChestEnd.right)
          .applyMove(ChestEnd.right)
          .applyMove(ChestEnd.left);

      expect(end.isGameOver, isTrue);
      expect(end.playerScore, 6);
      expect(end.computerScore, 6);
      expect(end.outcome, GameOutcome.draw);
    });

    test('bitmiş oyunda hamle uygulamaya çalışınca StateError fırlatır', () {
      final finished = GameState(
        levelNumber: 1,
        difficulty: DifficultyMode.easy,
        chests: const [],
        currentTurn: PlayerTurn.player,
        playerScore: 8,
        computerScore: 4,
      );

      expect(finished.isGameOver, isTrue);
      expect(() => finished.applyMove(ChestEnd.left), throwsStateError);
      expect(() => finished.applyMove(ChestEnd.right), throwsStateError);
    });

    test('geçersiz kurucu argümanlarında ArgumentError fırlatır', () {
      expect(
        () => GameState(
          levelNumber: 0,
          difficulty: DifficultyMode.easy,
          chests: [1, 2],
          currentTurn: PlayerTurn.player,
        ),
        throwsArgumentError,
      );
      expect(
        () => GameState(
          levelNumber: 1,
          difficulty: DifficultyMode.easy,
          chests: [1, 2],
          currentTurn: PlayerTurn.player,
          playerScore: -1,
        ),
        throwsArgumentError,
      );
      expect(
        () => GameState(
          levelNumber: 1,
          difficulty: DifficultyMode.easy,
          chests: [1, -3],
          currentTurn: PlayerTurn.player,
        ),
        throwsArgumentError,
      );
    });
  });
}
