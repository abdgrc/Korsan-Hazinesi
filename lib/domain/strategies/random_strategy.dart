import 'dart:math';

import '../models/game_enums.dart';
import '../models/move_choice.dart';
import 'opponent_strategy.dart';

/// Kolay mod: Sol ve sağ ucu eşit olasılıkla (%50 / %50) seçen strateji.
class RandomStrategy implements OpponentStrategy {
  RandomStrategy({Random? random}) : _random = random ?? Random();

  final Random _random;

  @override
  MoveChoice chooseMove(List<int> chests) {
    if (chests.isEmpty) {
      throw ArgumentError.value(
        chests,
        'chests',
        'Sandık listesi boş olamaz.',
      );
    }

    if (chests.length == 1) {
      return MoveChoice(
        chosenEnd: ChestEnd.left,
        goldValue: chests.first,
      );
    }

    final chooseLeft = _random.nextBool();
    return chooseLeft
        ? MoveChoice(chosenEnd: ChestEnd.left, goldValue: chests.first)
        : MoveChoice(chosenEnd: ChestEnd.right, goldValue: chests.last);
  }
}
