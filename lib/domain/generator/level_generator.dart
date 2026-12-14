import 'dart:math';

import '../models/game_enums.dart';
import '../models/level_config.dart';

/// BÃ¶lÃ¼m numarasÄ±ndan baÅŸlangÄ±Ã§ [LevelConfig] Ã¼reten arayÃ¼z.
abstract interface class LevelGenerator {
  LevelConfig generate(int levelNumber);
}

/// 1..200 arasÄ± tÃ¼m bÃ¶lÃ¼mler iÃ§in sabit seed ile deterministik sandÄ±k dizilimi
/// ve ilk baÅŸlayan tarafÄ± Ã¼reten bÃ¶lÃ¼m Ã¼reticisi.
class DeterministicLevelGenerator implements LevelGenerator {
  const DeterministicLevelGenerator();

  static const int minLevel = LevelConfig.minLevel;
  static const int maxLevel = LevelConfig.maxLevel;
  static const int maxChestCount = 100;

  /// BÃ¶lÃ¼m [levelNumber] iÃ§in kural gereÄŸi Ã¼retilecek sandÄ±k sayÄ±sÄ±nÄ± dÃ¶ner:
  /// `n = min(100, 4 + 2 * ((L - 1) ~/ 2))`.
  static int chestCountForLevel(int levelNumber) {
    _validateLevelNumber(levelNumber);
    return min(maxChestCount, 4 + 2 * ((levelNumber - 1) ~/ 2));
  }

  @override
  LevelConfig generate(int levelNumber) {
    final chestCount = chestCountForLevel(levelNumber);
    final random = Random(_seedForLevel(levelNumber));

    final firstTurn = random.nextBool()
        ? PlayerTurn.player
        : PlayerTurn.computer;

    final pool = List<int>.generate(2 * chestCount, (index) => index + 1);
    for (var i = pool.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final temp = pool[i];
      pool[i] = pool[j];
      pool[j] = temp;
    }

    return LevelConfig(
      levelNumber: levelNumber,
      chests: pool.sublist(0, chestCount),
      firstTurn: firstTurn,
    );
  }

  static void _validateLevelNumber(int levelNumber) {
    if (levelNumber < minLevel || levelNumber > maxLevel) {
      throw RangeError.range(
        levelNumber,
        minLevel,
        maxLevel,
        'levelNumber',
        'BÃ¶lÃ¼m numarasÄ± $minLevel ile $maxLevel arasÄ±nda olmalÄ±dÄ±r.',
      );
    }
  }

  static int _seedForLevel(int levelNumber) {
    // 1..200 aralÄ±ÄŸÄ± iÃ§in 32-bit sÄ±nÄ±rÄ±nda kalan sabit deterministik tohum.
    return levelNumber * 1000003 + 20260301;
  }
}
