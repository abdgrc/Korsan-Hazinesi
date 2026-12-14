import 'game_enums.dart';
import 'level_config.dart';

/// Aktif bir oyunun anlÄ±k ve deÄŸiÅŸmez durumunu temsil eder.
class GameState {
  GameState({
    required this.levelNumber,
    required this.difficulty,
    required List<int> chests,
    required this.currentTurn,
    this.playerScore = 0,
    this.computerScore = 0,
  }) : chests = List<int>.unmodifiable(chests) {
    if (levelNumber < LevelConfig.minLevel ||
        levelNumber > LevelConfig.maxLevel) {
      throw RangeError.range(
        levelNumber,
        LevelConfig.minLevel,
        LevelConfig.maxLevel,
        'levelNumber',
        'BÃ¶lÃ¼m numarasÄ± ${LevelConfig.minLevel} ile '
            '${LevelConfig.maxLevel} arasÄ±nda olmalÄ±dÄ±r.',
      );
    }
    if (playerScore < 0) {
      throw ArgumentError.value(
        playerScore,
        'playerScore',
        'Oyuncu puanÄ± negatif olamaz.',
      );
    }
    if (computerScore < 0) {
      throw ArgumentError.value(
        computerScore,
        'computerScore',
        'Bilgisayar puanÄ± negatif olamaz.',
      );
    }
    for (final gold in this.chests) {
      if (gold <= 0) {
        throw ArgumentError.value(
          chests,
          'chests',
          'TÃ¼m sandÄ±k altÄ±n deÄŸerleri pozitif tam sayÄ± olmalÄ±dÄ±r.',
        );
      }
    }
  }

  /// Verilen bÃ¶lÃ¼m kurulumu ve zorluk moduyla baÅŸlangÄ±Ã§ oyun durumunu oluÅŸturur.
  factory GameState.fromLevel(LevelConfig config, DifficultyMode difficulty) {
    return GameState(
      levelNumber: config.levelNumber,
      difficulty: difficulty,
      chests: config.chests,
      currentTurn: config.firstTurn,
    );
  }

  /// Oynanan bÃ¶lÃ¼mÃ¼n numarasÄ± (`1..200`).
  final int levelNumber;

  /// SeÃ§ili zorluk modu.
  final DifficultyMode difficulty;

  /// Kalan sandÄ±klarÄ±n altÄ±n deÄŸerleri (deÄŸiÅŸtirilemez).
  final List<int> chests;

  /// SÄ±radaki hamleyi yapacak taraf.
  final PlayerTurn currentTurn;

  /// Oyuncunun topladÄ±ÄŸÄ± toplam altÄ±n puanÄ±.
  final int playerScore;

  /// BilgisayarÄ±n topladÄ±ÄŸÄ± toplam altÄ±n puanÄ±.
  final int computerScore;

  /// TÃ¼m sandÄ±klar alÄ±ndÄ±ÄŸÄ±nda `true` dÃ¶ner.
  bool get isGameOver => chests.isEmpty;

  /// Oyun bitmiÅŸse kazanan/beraberlik sonucunu, devam ediyorsa `null` dÃ¶ner.
  GameOutcome? get outcome {
    if (!isGameOver) return null;
    if (playerScore > computerScore) return GameOutcome.playerWon;
    if (computerScore > playerScore) return GameOutcome.computerWon;
    return GameOutcome.draw;
  }

  /// SÄ±radaki taraf adÄ±na [end] ucundaki sandÄ±ÄŸÄ± alÄ±r ve yeni [GameState] dÃ¶ner.
  ///
  /// Oyun zaten bitmiÅŸse [StateError] fÄ±rlatÄ±r.
  GameState applyMove(ChestEnd end) {
    if (isGameOver) {
      throw StateError('Oyun zaten sona ermiÅŸ; yeni hamle uygulanamaz.');
    }

    final takenGold = end == ChestEnd.left ? chests.first : chests.last;
    final remainingChests = end == ChestEnd.left
        ? chests.sublist(1)
        : chests.sublist(0, chests.length - 1);

    final nextPlayerScore = currentTurn == PlayerTurn.player
        ? playerScore + takenGold
        : playerScore;
    final nextComputerScore = currentTurn == PlayerTurn.computer
        ? computerScore + takenGold
        : computerScore;

    return GameState(
      levelNumber: levelNumber,
      difficulty: difficulty,
      chests: remainingChests,
      currentTurn: currentTurn.opponent,
      playerScore: nextPlayerScore,
      computerScore: nextComputerScore,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GameState &&
        other.levelNumber == levelNumber &&
        other.difficulty == difficulty &&
        other.currentTurn == currentTurn &&
        other.playerScore == playerScore &&
        other.computerScore == computerScore &&
        _intListEquals(other.chests, chests);
  }

  @override
  int get hashCode => Object.hash(
    levelNumber,
    difficulty,
    currentTurn,
    playerScore,
    computerScore,
    Object.hashAll(chests),
  );

  @override
  String toString() =>
      'GameState(levelNumber: $levelNumber, difficulty: $difficulty, '
      'currentTurn: $currentTurn, playerScore: $playerScore, '
      'computerScore: $computerScore, chests: $chests)';
}

bool _intListEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
