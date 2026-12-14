import 'package:flutter/material.dart';

import '../../domain/generator/level_generator.dart';
import '../../domain/models/level_config.dart';
import '../theme/app_theme.dart';

/// 1..200 arası bölümlerde aralık sekmeleri ve ızgara ile hızlı seçim yapılmasını
/// sağlayan alt sayfa seçicisini açar.
Future<void> showLevelPickerSheet(
  BuildContext context, {
  required int currentLevel,
  required ValueChanged<int> onLevelSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return _LevelPickerSheet(
        currentLevel: currentLevel,
        onLevelSelected: (level) {
          Navigator.of(sheetContext).pop();
          onLevelSelected(level);
        },
      );
    },
  );
}

class _LevelPickerSheet extends StatefulWidget {
  const _LevelPickerSheet({
    required this.currentLevel,
    required this.onLevelSelected,
  });

  final int currentLevel;
  final ValueChanged<int> onLevelSelected;

  @override
  State<_LevelPickerSheet> createState() => _LevelPickerSheetState();
}

class _LevelPickerSheetState extends State<_LevelPickerSheet> {
  static const int _pageSize = 50;
  static const int _rangeCount = 4;

  late int _selectedRangeIndex;

  @override
  void initState() {
    super.initState();
    _selectedRangeIndex = ((widget.currentLevel - 1) ~/ _pageSize).clamp(
      0,
      _rangeCount - 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rangeStart = _selectedRangeIndex * _pageSize + LevelConfig.minLevel;
    final rangeEnd = (rangeStart + _pageSize - 1).clamp(
      LevelConfig.minLevel,
      LevelConfig.maxLevel,
    );
    final itemCount = rangeEnd - rangeStart + 1;

    final firstChestCount = DeterministicLevelGenerator.chestCountForLevel(
      rangeStart,
    );
    final lastChestCount = DeterministicLevelGenerator.chestCountForLevel(
      rangeEnd,
    );
    final chestInfo = firstChestCount == lastChestCount
        ? '$firstChestCount sandık'
        : '$firstChestCount–$lastChestCount sandık';

    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.72;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: maxSheetHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Bölüm Seç (1–200)',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Kapat',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_rangeCount, (index) {
                    final start = index * _pageSize + 1;
                    final end = start + _pageSize - 1;
                    final selected = index == _selectedRangeIndex;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$start–$end'),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: AppTheme.goldDark,
                        backgroundColor: AppTheme.surfaceElevated,
                        side: BorderSide(
                          color: selected ? AppTheme.gold : AppTheme.border,
                        ),
                        labelStyle: TextStyle(
                          color: selected
                              ? AppTheme.gold
                              : AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedRangeIndex = index);
                        },
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bölüm $rangeStart–$rangeEnd • $chestInfo',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  itemCount: itemCount,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.15,
                  ),
                  itemBuilder: (context, index) {
                    final level = rangeStart + index;
                    final isSelected = level == widget.currentLevel;

                    return Material(
                      color: isSelected
                          ? AppTheme.goldDark
                          : AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => widget.onLevelSelected(level),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.gold
                                  : AppTheme.border,
                              width: isSelected ? 1.6 : 1,
                            ),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$level',
                              style: TextStyle(
                                color: isSelected
                                    ? AppTheme.gold
                                    : AppTheme.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
