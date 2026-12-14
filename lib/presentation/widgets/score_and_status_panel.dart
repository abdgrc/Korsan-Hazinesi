import 'package:flutter/material.dart';

import '../../domain/models/game_enums.dart';
import '../../domain/models/game_state.dart';
import '../theme/app_theme.dart';

/// Oyuncu ve Bilgisayar puanlarını yan yana, yüksek kontrastla gösteren panel.
class ScoreBoard extends StatelessWidget {
  const ScoreBoard({
    super.key,
    required this.playerScore,
    required this.computerScore,
    required this.currentTurn,
    required this.isGameOver,
  });

  final int playerScore;
  final int computerScore;
  final PlayerTurn currentTurn;
  final bool isGameOver;

  @override
  Widget build(BuildContext context) {
    final isPlayerActive = !isGameOver && currentTurn == PlayerTurn.player;
    final isComputerActive = !isGameOver && currentTurn == PlayerTurn.computer;

    return Row(
      children: [
        Expanded(
          child: _ScoreTile(
            label: 'Oyuncu',
            score: playerScore,
            accentColor: AppTheme.gold,
            isActive: isPlayerActive,
            valueKey: const Key('player_score_value'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ScoreTile(
            label: 'Bilgisayar',
            score: computerScore,
            accentColor: AppTheme.computerAccent,
            isActive: isComputerActive,
            valueKey: const Key('computer_score_value'),
          ),
        ),
      ],
    );
  }
}

class _ScoreTile extends StatelessWidget {
  const _ScoreTile({
    required this.label,
    required this.score,
    required this.accentColor,
    required this.isActive,
    required this.valueKey,
  });

  final String label;
  final int score;
  final Color accentColor;
  final bool isActive;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive ? accentColor : AppTheme.border,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isActive ? accentColor : AppTheme.textMuted,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$score',
              key: valueKey,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Oyun sırasını veya oyun bitiş sonucunu aksiyon düğmeleriyle gösteren bant.
class TurnStatusBanner extends StatelessWidget {
  const TurnStatusBanner({
    super.key,
    required this.state,
    required this.isComputerThinking,
    required this.onRestart,
    this.onNextLevel,
  });

  final GameState state;
  final bool isComputerThinking;
  final VoidCallback onRestart;
  final VoidCallback? onNextLevel;

  @override
  Widget build(BuildContext context) {
    if (state.isGameOver) {
      return _buildGameOverBanner();
    }

    final isComputerTurn =
        isComputerThinking || state.currentTurn == PlayerTurn.computer;
    final accentColor = isComputerTurn
        ? AppTheme.computerAccent
        : AppTheme.gold;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          if (isComputerTurn)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.computerAccent,
              ),
            )
          else
            const Icon(Icons.touch_app_rounded, size: 18, color: AppTheme.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isComputerTurn ? 'Bilgisayar düşünüyor...' : 'Sıra sizde',
              style: TextStyle(
                color: isComputerTurn ? AppTheme.textPrimary : AppTheme.gold,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOverBanner() {
    final outcome = state.outcome ?? GameOutcome.draw;
    final (String title, Color accentColor, IconData icon) = switch (outcome) {
      GameOutcome.playerWon => (
        'Kazandınız!',
        AppTheme.positive,
        Icons.emoji_events_rounded,
      ),
      GameOutcome.computerWon => (
        'Bilgisayar kazandı',
        AppTheme.negative,
        Icons.smart_toy_rounded,
      ),
      GameOutcome.draw => (
        'Berabere',
        AppTheme.gold,
        Icons.balance_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onRestart,
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: const Text('Tekrar Oyna'),
              ),
              if (onNextLevel != null)
                FilledButton.icon(
                  onPressed: onNextLevel,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Sonraki Bölüm'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
