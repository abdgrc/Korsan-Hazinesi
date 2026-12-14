import 'package:flutter/material.dart';

import '../../domain/models/game_enums.dart';
import '../../domain/models/move_choice.dart';
import '../theme/app_theme.dart';
import '../widgets/chest_strip.dart';

/// Zor (Dinamik Programlama) modunda bilgisayarın son hamlesini hangi beklenen
/// puan farklarıyla seçtiğini açıklayan ekran.
class DpExplanationScreen extends StatefulWidget {
  const DpExplanationScreen({super.key, required this.snapshot});

  final DpExplanationSnapshot snapshot;

  /// Puan farkını işaretli metin (`+6`, `-2`, `0`) olarak biçimlendirir.
  static String formatSignedDiff(int diff) {
    if (diff > 0) return '+$diff';
    return '$diff';
  }

  @override
  State<DpExplanationScreen> createState() => _DpExplanationScreenState();
}

class _DpExplanationScreenState extends State<DpExplanationScreen> {
  late final ScrollController _stripScrollController;

  @override
  void initState() {
    super.initState();
    _stripScrollController = ScrollController();
  }

  @override
  void dispose() {
    _stripScrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd(ChestEnd end) {
    if (!_stripScrollController.hasClients) return;
    final target = end == ChestEnd.left
        ? 0.0
        : _stripScrollController.position.maxScrollExtent;
    _stripScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final chests = snapshot.chestsBeforeMove;
    final leftValue = chests.first;
    final rightValue = chests.last;
    final isLeftChosen = snapshot.chosenEnd == ChestEnd.left;

    return Scaffold(
      appBar: AppBar(title: const Text('Neden bu sandık?')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionCard(
                title: 'Karar anındaki dizi',
                trailingText: '${chests.length} sandık',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ChestStrip(
                      chests: chests,
                      highlightedEnd: snapshot.chosenEnd,
                      autoFocusHighlightedEnd: true,
                      scrollController: _stripScrollController,
                    ),
                    if (chests.length > 6) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: TextButton.icon(
                              onPressed: () => _scrollToEnd(ChestEnd.left),
                              icon: const Icon(
                                Icons.first_page_rounded,
                                size: 18,
                              ),
                              label: Text(
                                'Sol uç ($leftValue)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.textSecondary,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: TextButton.icon(
                              onPressed: () => _scrollToEnd(ChestEnd.right),
                              icon: const Icon(
                                Icons.last_page_rounded,
                                size: 18,
                              ),
                              iconAlignment: IconAlignment.end,
                              label: Text(
                                'Sağ uç ($rightValue)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.textSecondary,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Beklenen puan farkı',
                subtitle:
                    'Her iki tarafın da en iyi hamleleri oynadığı varsayımıyla '
                    'bilgisayar lehine beklenen oyun sonu farkı.',
                child: Column(
                  children: [
                    _DiffOptionRow(
                      label: 'Sol uç ($leftValue)',
                      diff: snapshot.leftDiff,
                      isChosen: isLeftChosen,
                    ),
                    const SizedBox(height: 10),
                    _DiffOptionRow(
                      label: 'Sağ uç ($rightValue)',
                      diff: snapshot.rightDiff,
                      isChosen: !isLeftChosen,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.goldDark,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.gold, width: 1.4),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppTheme.gold,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isLeftChosen ? 'Sol uç seçildi.' : 'Sağ uç seçildi.',
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailingText,
  });

  final String title;
  final String? subtitle;
  final String? trailingText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (trailingText != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Text(
                    trailingText!,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _DiffOptionRow extends StatelessWidget {
  const _DiffOptionRow({
    required this.label,
    required this.diff,
    required this.isChosen,
  });

  final String label;
  final int diff;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final diffColor = diff > 0
        ? AppTheme.positive
        : diff < 0
        ? AppTheme.negative
        : AppTheme.neutral;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isChosen ? AppTheme.goldDark : AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isChosen ? AppTheme.gold : AppTheme.border,
          width: isChosen ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isChosen ? AppTheme.textPrimary : AppTheme.textSecondary,
                fontSize: 15,
                fontWeight: isChosen ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: diffColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: diffColor.withValues(alpha: 0.5)),
            ),
            child: Text(
              DpExplanationScreen.formatSignedDiff(diff),
              style: TextStyle(
                color: diffColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
