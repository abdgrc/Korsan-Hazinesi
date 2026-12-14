import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/game_enums.dart';
import '../theme/app_theme.dart';

/// 4..100 arası sandık dizisini yatay kaydırılabilir tek sıra hâlinde gösteren
/// yeniden kullanılabilir şerit bileşeni.
///
/// Etkileşimli modda yalnızca en soldaki ve en sağdaki sandık vurgulanır ve
/// tıklanabilir olur. Açıklama modunda [highlightedEnd] belirgin çerçeveyle
/// öne çıkarılır.
class ChestStrip extends StatefulWidget {
  const ChestStrip({
    super.key,
    required this.chests,
    this.isInteractive = false,
    this.onSelectEnd,
    this.highlightedEnd,
    this.autoFocusHighlightedEnd = false,
    this.scrollController,
    this.height = 108,
  });

  static const double itemExtent = 78;

  final List<int> chests;
  final bool isInteractive;
  final ValueChanged<ChestEnd>? onSelectEnd;
  final ChestEnd? highlightedEnd;
  final bool autoFocusHighlightedEnd;
  final ScrollController? scrollController;
  final double height;

  @override
  State<ChestStrip> createState() => _ChestStripState();
}

class _ChestStripState extends State<ChestStrip> {
  ScrollController? _internalController;

  ScrollController get _effectiveController =>
      widget.scrollController ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.scrollController == null) {
      _internalController = ScrollController();
    }
    _scheduleFocusIfNeeded();
  }

  @override
  void didUpdateWidget(covariant ChestStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      if (oldWidget.scrollController == null) {
        _internalController?.dispose();
        _internalController = null;
      }
      if (widget.scrollController == null) {
        _internalController = ScrollController();
      }
    }

    if (widget.autoFocusHighlightedEnd &&
        (oldWidget.highlightedEnd != widget.highlightedEnd ||
            oldWidget.chests != widget.chests)) {
      _scheduleFocusIfNeeded();
    }
  }

  void _scheduleFocusIfNeeded() {
    if (!widget.autoFocusHighlightedEnd ||
        widget.highlightedEnd != ChestEnd.right) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_effectiveController.hasClients) return;
      final maxExtent = _effectiveController.position.maxScrollExtent;
      if (maxExtent > 0) {
        _effectiveController.jumpTo(maxExtent);
      }
    });
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.chests.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const Center(
          child: Text(
            'Tüm sandıklar toplandı',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalItemsWidth = widget.chests.length * ChestStrip.itemExtent;
          final horizontalPadding = math.max(
            12.0,
            (constraints.maxWidth - totalItemsWidth) / 2,
          );

          return ListView.builder(
            controller: _effectiveController,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 6,
            ),
            itemCount: widget.chests.length,
            itemExtent: ChestStrip.itemExtent,
            itemBuilder: (context, index) {
              final value = widget.chests[index];
              final isLeft = index == 0;
              final isRight = index == widget.chests.length - 1;
              final isSingle = widget.chests.length == 1;
              final isEnd = isLeft || isRight;

              final isExplanationMode = widget.highlightedEnd != null;
              final isChosenInExplanation =
                  isExplanationMode &&
                  ((widget.highlightedEnd == ChestEnd.left && isLeft) ||
                      (widget.highlightedEnd == ChestEnd.right && isRight));

              final canTap =
                  !isExplanationMode &&
                  widget.isInteractive &&
                  isEnd &&
                  widget.onSelectEnd != null;

              VoidCallback? onTap;
              if (canTap) {
                final end = isLeft ? ChestEnd.left : ChestEnd.right;
                onTap = () => widget.onSelectEnd!(end);
              }

              String? badgeText;
              if (isChosenInExplanation) {
                badgeText = 'SEÇİLDİ';
              } else if (isSingle) {
                badgeText = 'SON';
              } else if (isLeft) {
                badgeText = 'SOL';
              } else if (isRight) {
                badgeText = 'SAĞ';
              }

              final _ChestVisualState visualState;
              if (isExplanationMode) {
                if (isChosenInExplanation) {
                  visualState = _ChestVisualState.selected;
                } else if (isEnd) {
                  visualState = _ChestVisualState.candidateEnd;
                } else {
                  visualState = _ChestVisualState.passive;
                }
              } else {
                if (isEnd && widget.isInteractive) {
                  visualState = _ChestVisualState.activeEnd;
                } else if (isEnd) {
                  visualState = _ChestVisualState.candidateEnd;
                } else {
                  visualState = _ChestVisualState.passive;
                }
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _ChestTile(
                  key: ValueKey('chest_tile_$index'),
                  value: value,
                  badgeText: badgeText,
                  visualState: visualState,
                  onTap: onTap,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

enum _ChestVisualState {
  activeEnd,
  selected,
  candidateEnd,
  passive,
}

class _ChestTile extends StatelessWidget {
  const _ChestTile({
    super.key,
    required this.value,
    required this.badgeText,
    required this.visualState,
    required this.onTap,
  });

  final int value;
  final String? badgeText;
  final _ChestVisualState visualState;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isHighlighted =
        visualState == _ChestVisualState.activeEnd ||
        visualState == _ChestVisualState.selected;

    final Color backgroundColor = switch (visualState) {
      _ChestVisualState.activeEnd ||
      _ChestVisualState.selected => AppTheme.goldDark,
      _ChestVisualState.candidateEnd => AppTheme.surfaceElevated,
      _ChestVisualState.passive => AppTheme.surface,
    };

    final Color borderColor = switch (visualState) {
      _ChestVisualState.activeEnd || _ChestVisualState.selected => AppTheme.gold,
      _ChestVisualState.candidateEnd => AppTheme.textSecondary,
      _ChestVisualState.passive => AppTheme.border,
    };

    final double borderWidth = switch (visualState) {
      _ChestVisualState.selected => 2.5,
      _ChestVisualState.activeEnd => 2.0,
      _ChestVisualState.candidateEnd => 1.2,
      _ChestVisualState.passive => 1.0,
    };

    final Color valueColor = switch (visualState) {
      _ChestVisualState.activeEnd ||
      _ChestVisualState.selected => AppTheme.textPrimary,
      _ChestVisualState.candidateEnd => AppTheme.textSecondary,
      _ChestVisualState.passive => AppTheme.textMuted,
    };

    final Color badgeColor = switch (visualState) {
      _ChestVisualState.activeEnd || _ChestVisualState.selected => AppTheme.gold,
      _ChestVisualState.candidateEnd => AppTheme.textSecondary,
      _ChestVisualState.passive => AppTheme.textMuted,
    };

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: AppTheme.gold.withValues(alpha: 0.2),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: isHighlighted
                ? [
                    BoxShadow(
                      color: AppTheme.gold.withValues(alpha: 0.18),
                      blurRadius: 10,
                      spreadRadius: 0.5,
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (badgeText != null)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      badgeText!,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 12),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$value',
                    style: TextStyle(
                      color: valueColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Icon(
                  Icons.inventory_2_outlined,
                  size: 14,
                  color: isHighlighted ? AppTheme.gold : AppTheme.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
