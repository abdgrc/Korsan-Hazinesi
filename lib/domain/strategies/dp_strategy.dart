import 'dart:math';

import '../models/game_enums.dart';
import '../models/move_choice.dart';
import 'opponent_strategy.dart';

/// Zor mod (Dinamik Programlama): Oyuncunun her zaman en iyi yanıtı vereceğini
/// varsayarak Bottom-Up O(n^2) DP tablosuyla beklenen puan farkını maksimize
/// eden ucu seçer.
class DpStrategy implements OpponentStrategy {
  const DpStrategy();

  @override
  MoveChoice chooseMove(List<int> chests) {
    if (chests.isEmpty) {
      throw ArgumentError.value(
        chests,
        'chests',
        'Sandık listesi boş olamaz.',
      );
    }

    final n = chests.length;
    if (n == 1) {
      final onlyGold = chests.first;
      return MoveChoice(
        chosenEnd: ChestEnd.left,
        goldValue: onlyGold,
        explanation: DpExplanationSnapshot(
          chestsBeforeMove: chests,
          leftDiff: onlyGold,
          rightDiff: onlyGold,
          chosenEnd: ChestEnd.left,
        ),
      );
    }

    // dp[l][r]: [l..r] aralığında sırası gelen tarafın elde edebileceği en iyi
    // puan farkı (kısa aralıklardan uzun aralıklara Bottom-Up doldurulur).
    final dp = List<List<int>>.generate(n, (_) => List<int>.filled(n, 0));

    for (var i = 0; i < n; i++) {
      dp[i][i] = chests[i];
    }

    for (var length = 2; length <= n; length++) {
      for (var left = 0; left <= n - length; left++) {
        final right = left + length - 1;
        final takeLeft = chests[left] - dp[left + 1][right];
        final takeRight = chests[right] - dp[left][right - 1];
        dp[left][right] = max(takeLeft, takeRight);
      }
    }

    final leftDiff = chests.first - dp[1][n - 1];
    final rightDiff = chests.last - dp[0][n - 2];

    final chosenEnd = leftDiff >= rightDiff ? ChestEnd.left : ChestEnd.right;
    final goldValue = chosenEnd == ChestEnd.left ? chests.first : chests.last;

    return MoveChoice(
      chosenEnd: chosenEnd,
      goldValue: goldValue,
      explanation: DpExplanationSnapshot(
        chestsBeforeMove: chests,
        leftDiff: leftDiff,
        rightDiff: rightDiff,
        chosenEnd: chosenEnd,
      ),
    );
  }
}
