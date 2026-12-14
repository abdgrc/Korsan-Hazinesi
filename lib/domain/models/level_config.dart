import 'game_enums.dart';

/// Tek bir bÃ¶lÃ¼mÃ¼n baÅŸlangÄ±Ã§ kurulumunu taÅŸÄ±yan deÄŸiÅŸmez deÄŸer nesnesi.
class LevelConfig {
  static const int minLevel = 1;
  static const int maxLevel = 200;

  LevelConfig({
    required this.levelNumber,
    required List<int> chests,
    required this.firstTurn,
  }) : chests = List<int>.unmodifiable(chests) {
    if (levelNumber < minLevel || levelNumber > maxLevel) {
      throw RangeError.range(
        levelNumber,
        minLevel,
        maxLevel,
        'levelNumber',
        'BÃ¶lÃ¼m numarasÄ± $minLevel ile $maxLevel arasÄ±nda olmalÄ±dÄ±r.',
      );
    }
    if (this.chests.isEmpty) {
      throw ArgumentError.value(
        chests,
        'chests',
        'SandÄ±k listesi boÅŸ olamaz.',
      );
    }
    final seen = <int>{};
    for (final gold in this.chests) {
      if (gold <= 0) {
        throw ArgumentError.value(
          chests,
          'chests',
          'TÃ¼m sandÄ±k altÄ±n deÄŸerleri pozitif tam sayÄ± olmalÄ±dÄ±r.',
        );
      }
      if (!seen.add(gold)) {
        throw ArgumentError.value(
          chests,
          'chests',
          'SandÄ±k altÄ±n deÄŸerleri benzersiz (tekrarsÄ±z) olmalÄ±dÄ±r.',
        );
      }
    }
  }

  /// BÃ¶lÃ¼m numarasÄ± (`1..200`).
  final int levelNumber;

  /// BaÅŸlangÄ±Ã§ sandÄ±k dizilimi (deÄŸiÅŸtirilemez).
  final List<int> chests;

  /// Ä°lk hamleyi yapacak taraf.
  final PlayerTurn firstTurn;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LevelConfig &&
        other.levelNumber == levelNumber &&
        other.firstTurn == firstTurn &&
        _intListEquals(other.chests, chests);
  }

  @override
  int get hashCode =>
      Object.hash(levelNumber, firstTurn, Object.hashAll(chests));

  @override
  String toString() =>
      'LevelConfig(levelNumber: $levelNumber, firstTurn: $firstTurn, '
      'chests: $chests)';
}

bool _intListEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
