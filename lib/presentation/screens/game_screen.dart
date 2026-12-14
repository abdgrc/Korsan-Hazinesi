import 'package:flutter/material.dart';

import '../../application/game_controller.dart';
import '../../domain/models/game_enums.dart';
import '../../domain/models/level_config.dart';
import '../theme/app_theme.dart';
import '../widgets/chest_strip.dart';
import '../widgets/game_controls_bar.dart';
import '../widgets/level_picker_sheet.dart';
import '../widgets/score_and_status_panel.dart';
import 'dp_explanation_screen.dart';

/// Korsan Hazinesi ana oyun ekranı.
///
/// Dışarıdan [controller] verilirse yaşam döngüsü çağıran tarafa aittir;
/// verilmezse ekran kendi [GameController] örneğini oluşturur ve `dispose()`
/// sırasında temizler.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, this.controller});

  final GameController? controller;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController _controller;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _initController(widget.controller);
  }

  @override
  void didUpdateWidget(covariant GameScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (_ownsController) {
        _controller.dispose();
      }
      _initController(widget.controller);
    }
  }

  void _initController(GameController? externalController) {
    if (externalController != null) {
      _controller = externalController;
      _ownsController = false;
    } else {
      _controller = GameController();
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openExplanationScreen() {
    final snapshot = _controller.lastDpExplanation;
    if (snapshot == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DpExplanationScreen(snapshot: snapshot),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final state = _controller.state;
        final canPlayMove =
            !state.isGameOver &&
            !_controller.isComputerThinking &&
            state.currentTurn == PlayerTurn.player;

        final leftValue = state.chests.isNotEmpty ? state.chests.first : null;
        final rightValue = state.chests.isNotEmpty ? state.chests.last : null;
        final hasPreviousLevel = state.levelNumber > LevelConfig.minLevel;
        final hasNextLevel = state.levelNumber < LevelConfig.maxLevel;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Korsan Hazinesi'),
            actions: [
              IconButton(
                onPressed: _controller.restartLevel,
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Yeniden Başlat',
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _LevelAndModeControls(
                        levelNumber: state.levelNumber,
                        difficulty: state.difficulty,
                        onPreviousLevel: hasPreviousLevel
                            ? () => _controller.startLevel(
                                state.levelNumber - 1,
                              )
                            : null,
                        onNextLevel: hasNextLevel
                            ? () => _controller.startLevel(
                                state.levelNumber + 1,
                              )
                            : null,
                        onOpenLevelPicker: () => showLevelPickerSheet(
                          context,
                          currentLevel: state.levelNumber,
                          onLevelSelected: _controller.startLevel,
                        ),
                        onModeSelected: _controller.selectMode,
                      ),
                      const SizedBox(height: 14),
                      ScoreBoard(
                        playerScore: state.playerScore,
                        computerScore: state.computerScore,
                        currentTurn: state.currentTurn,
                        isGameOver: state.isGameOver,
                      ),
                      const SizedBox(height: 12),
                      TurnStatusBanner(
                        state: state,
                        isComputerThinking: _controller.isComputerThinking,
                        onRestart: _controller.restartLevel,
                        onNextLevel: hasNextLevel
                            ? () => _controller.startLevel(
                                state.levelNumber + 1,
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),
                      _ChestBoardCard(
                        chests: state.chests,
                        isInteractive: canPlayMove,
                        isGameOver: state.isGameOver,
                        onSelectEnd: _controller.playPlayerMove,
                      ),
                    ],
                  ),
                ),
              ),
              GameControlsBar(
                leftChestValue: leftValue,
                rightChestValue: rightValue,
                canPlayMove: canPlayMove,
                canShowExplanation: _controller.canShowExplanation,
                onPickLeft: () => _controller.playPlayerMove(ChestEnd.left),
                onPickRight: () => _controller.playPlayerMove(ChestEnd.right),
                onShowExplanation: _openExplanationScreen,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LevelAndModeControls extends StatelessWidget {
  const _LevelAndModeControls({
    required this.levelNumber,
    required this.difficulty,
    required this.onPreviousLevel,
    required this.onNextLevel,
    required this.onOpenLevelPicker,
    required this.onModeSelected,
  });

  final int levelNumber;
  final DifficultyMode difficulty;
  final VoidCallback? onPreviousLevel;
  final VoidCallback? onNextLevel;
  final VoidCallback onOpenLevelPicker;
  final ValueChanged<DifficultyMode> onModeSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onPreviousLevel,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'Önceki Bölüm',
                visualDensity: VisualDensity.compact,
              ),
              Expanded(
                child: InkWell(
                  onTap: onOpenLevelPicker,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'Bölüm $levelNumber',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.expand_more_rounded,
                          size: 18,
                          color: AppTheme.gold,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onNextLevel,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'Sonraki Bölüm',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SegmentedButton<DifficultyMode>(
          showSelectedIcon: false,
          selected: <DifficultyMode>{difficulty},
          onSelectionChanged: (selection) {
            if (selection.isNotEmpty) {
              onModeSelected(selection.first);
            }
          },
          segments: const [
            ButtonSegment<DifficultyMode>(
              value: DifficultyMode.easy,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Kolay', maxLines: 1),
              ),
            ),
            ButtonSegment<DifficultyMode>(
              value: DifficultyMode.medium,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Orta', maxLines: 1),
              ),
            ),
            ButtonSegment<DifficultyMode>(
              value: DifficultyMode.hard,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Zor', maxLines: 1),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChestBoardCard extends StatelessWidget {
  const _ChestBoardCard({
    required this.chests,
    required this.isInteractive,
    required this.isGameOver,
    required this.onSelectEnd,
  });

  final List<int> chests;
  final bool isInteractive;
  final bool isGameOver;
  final ValueChanged<ChestEnd> onSelectEnd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Sandık Dizisi',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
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
                    'Kalan: ${chests.length}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ChestStrip(
            chests: chests,
            isInteractive: isInteractive,
            onSelectEnd: onSelectEnd,
          ),
          if (!isGameOver) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                isInteractive
                    ? 'Yalnızca en soldaki veya en sağdaki sandık alınabilir.'
                    : 'Bilgisayar hamlesini tamamlıyor...',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
