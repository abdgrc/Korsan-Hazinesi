import '../models/game_enums.dart';
import '../models/move_choice.dart';
import 'opponent_strategy.dart';

/// Orta mod (Açgözlü / Greedy): Sol ve sağ uçtaki altın değerlerinden büyük
/// olanı seçer. Tek sandık veya eşit uçlarda deterministik olarak [ChestEnd.left]
/// seçer.
class GreedyStrategy implements OpponentStrategy {
  const GreedyStrategy();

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

    final leftGold = chests.first;
    final rightGold = chests.last;

    if (leftGold >= rightGold) {
      return MoveChoice(
        chosenEnd: ChestEnd.left,
        goldValue: leftGold,
      );
    }

    return MoveChoice(
      chosenEnd: ChestEnd.right,
      goldValue: rightGold,
    );
  }
}
