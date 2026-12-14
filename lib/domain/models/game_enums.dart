/// Oyun sırasının hangi tarafta olduğunu temsil eder.
enum PlayerTurn {
  player,
  computer;

  /// Mevcut tarafın rakibini döner.
  PlayerTurn get opponent => switch (this) {
    PlayerTurn.player => PlayerTurn.computer,
    PlayerTurn.computer => PlayerTurn.player,
  };
}

/// Sandık dizisinin seçilebilecek uçlarını temsil eder.
enum ChestEnd {
  left,
  right,
}

/// Rakip yapay zekâ zorluk modlarını temsil eder.
enum DifficultyMode {
  easy,
  medium,
  hard,
}

/// Tamamlanmış bir oyunun sonucunu temsil eder.
enum GameOutcome {
  playerWon,
  computerWon,
  draw,
}
