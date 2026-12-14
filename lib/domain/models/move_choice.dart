import 'game_enums.dart';

/// Zor (DP) modunda bilgisayar hamlesinin gerekçesini saklayan değişmez kayıt.
class DpExplanationSnapshot {
  DpExplanationSnapshot({
    required List<int> chestsBeforeMove,
    required this.leftDiff,
    required this.rightDiff,
    required this.chosenEnd,
  }) : chestsBeforeMove = List<int>.unmodifiable(chestsBeforeMove) {
    if (this.chestsBeforeMove.isEmpty) {
      throw ArgumentError.value(
        chestsBeforeMove,
        'chestsBeforeMove',
        'Hamle öncesi sandık listesi boş olamaz.',
      );
    }
  }

  /// Hamleden hemen önceki sandık altın değerleri (değiştirilemez).
  final List<int> chestsBeforeMove;

  /// Sol uç seçildiğinde oyun sonunda beklenen puan farkı.
  final int leftDiff;

  /// Sağ uç seçildiğinde oyun sonunda beklenen puan farkı.
  final int rightDiff;

  /// Seçilen uç.
  final ChestEnd chosenEnd;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DpExplanationSnapshot &&
        _intListEquals(other.chestsBeforeMove, chestsBeforeMove) &&
        other.leftDiff == leftDiff &&
        other.rightDiff == rightDiff &&
        other.chosenEnd == chosenEnd;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(chestsBeforeMove),
    leftDiff,
    rightDiff,
    chosenEnd,
  );

  @override
  String toString() =>
      'DpExplanationSnapshot(chestsBeforeMove: $chestsBeforeMove, '
      'leftDiff: $leftDiff, rightDiff: $rightDiff, chosenEnd: $chosenEnd)';
}

/// Rakip stratejisinin ürettiği değişmez hamle kararı.
class MoveChoice {
  MoveChoice({
    required this.chosenEnd,
    required this.goldValue,
    this.explanation,
  }) {
    if (goldValue <= 0) {
      throw ArgumentError.value(
        goldValue,
        'goldValue',
        'Altın değeri pozitif bir tam sayı olmalıdır.',
      );
    }
  }

  /// Seçilen uç (sol veya sağ).
  final ChestEnd chosenEnd;

  /// Seçilen uçtaki sandığın altın değeri.
  final int goldValue;

  /// Zor (DP) modunda açıklanabilirlik verisi; diğer modlarda `null`.
  final DpExplanationSnapshot? explanation;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MoveChoice &&
        other.chosenEnd == chosenEnd &&
        other.goldValue == goldValue &&
        other.explanation == explanation;
  }

  @override
  int get hashCode => Object.hash(chosenEnd, goldValue, explanation);

  @override
  String toString() =>
      'MoveChoice(chosenEnd: $chosenEnd, goldValue: $goldValue, '
      'explanation: $explanation)';
}

bool _intListEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
