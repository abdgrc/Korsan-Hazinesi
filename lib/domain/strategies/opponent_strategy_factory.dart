import 'dart:math';

import '../models/game_enums.dart';
import 'dp_strategy.dart';
import 'greedy_strategy.dart';
import 'opponent_strategy.dart';
import 'random_strategy.dart';

/// [DifficultyMode] değerini karşılık gelen [OpponentStrategy] uygulamasına
/// eşleyen fabrika. Üst katmanları somut strateji sınıflarından izole eder.
class OpponentStrategyFactory {
  const OpponentStrategyFactory({Random? random}) : _random = random;

  final Random? _random;

  /// Verilen [mode] için uygun rakip stratejisini döner.
  OpponentStrategy create(DifficultyMode mode) {
    return switch (mode) {
      DifficultyMode.easy => RandomStrategy(random: _random),
      DifficultyMode.medium => const GreedyStrategy(),
      DifficultyMode.hard => const DpStrategy(),
    };
  }
}
