import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Sandık dizisi kaydırılırken ekranın altında sabit kalan hamle ve DP
/// açıklama kontrol çubuğu.
class GameControlsBar extends StatelessWidget {
  const GameControlsBar({
    super.key,
    required this.leftChestValue,
    required this.rightChestValue,
    required this.canPlayMove,
    required this.canShowExplanation,
    required this.onPickLeft,
    required this.onPickRight,
    required this.onShowExplanation,
  });

  final int? leftChestValue;
  final int? rightChestValue;
  final bool canPlayMove;
  final bool canShowExplanation;
  final VoidCallback onPickLeft;
  final VoidCallback onPickRight;
  final VoidCallback onShowExplanation;

  @override
  Widget build(BuildContext context) {
    final leftLabel = leftChestValue != null
        ? 'Solu al ($leftChestValue)'
        : 'Solu al';
    final rightLabel = rightChestValue != null
        ? 'Sağı al ($rightChestValue)'
        : 'Sağı al';

    final canPickLeft = canPlayMove && leftChestValue != null;
    final canPickRight = canPlayMove && rightChestValue != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: canPickLeft ? onPickLeft : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(leftLabel, maxLines: 1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: canPickRight ? onPickRight : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(rightLabel, maxLines: 1),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: canShowExplanation ? onShowExplanation : null,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: canShowExplanation
                        ? AppTheme.gold.withValues(alpha: 0.7)
                        : AppTheme.border,
                  ),
                  foregroundColor: canShowExplanation
                      ? AppTheme.gold
                      : AppTheme.textMuted,
                ),
                icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                label: const Text('Neden bu sandık?'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
