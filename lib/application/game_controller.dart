import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/generator/level_generator.dart';
import '../domain/models/game_enums.dart';
import '../domain/models/game_state.dart';
import '../domain/models/level_config.dart';
import '../domain/models/move_choice.dart';
import '../domain/strategies/opponent_strategy.dart';
import '../domain/strategies/opponent_strategy_factory.dart';

/// Oyun akışını, tur yönetimini ve bilgisayar hamle zamanlamasını yöneten
/// uygulama katmanı denetleyicisi.
class GameController extends ChangeNotifier {
  GameController({
    LevelGenerator? levelGenerator,
    OpponentStrategyFactory? strategyFactory,
    Duration computerMoveDelay = const Duration(milliseconds: 350),
    int initialLevel = LevelConfig.minLevel,
    DifficultyMode initialMode = DifficultyMode.medium,
  }) : _levelGenerator = levelGenerator ?? const DeterministicLevelGenerator(),
       _strategyFactory = strategyFactory ?? const OpponentStrategyFactory(),
       _computerMoveDelay = computerMoveDelay {
    if (computerMoveDelay.isNegative) {
      throw ArgumentError.value(
        computerMoveDelay,
        'computerMoveDelay',
        'Bilgisayar hamle gecikmesi negatif olamaz.',
      );
    }

    _currentLevel = _levelGenerator.generate(initialLevel);
    _strategy = _strategyFactory.create(initialMode);
    _state = GameState.fromLevel(_currentLevel, initialMode);
    _scheduleComputerMoveIfNeeded(notify: false);
  }

  final LevelGenerator _levelGenerator;
  final OpponentStrategyFactory _strategyFactory;
  final Duration _computerMoveDelay;

  late LevelConfig _currentLevel;
  late OpponentStrategy _strategy;
  late GameState _state;

  bool _isComputerThinking = false;
  DpExplanationSnapshot? _lastDpExplanation;
  Timer? _computerMoveTimer;
  int _sessionId = 0;
  bool _isDisposed = false;

  /// Mevcut bölümün başlangıç yapılandırması (sandık dizilimi ve ilk sıra).
  LevelConfig get currentLevel => _currentLevel;

  /// Aktif oyunun anlık değişmez durumu.
  GameState get state => _state;

  /// Bilgisayar gecikmeli hamlesini hazırlarken `true` döner.
  bool get isComputerThinking => _isComputerThinking;

  /// Zor (DP) modundaki son bilgisayar hamlesinin açıklama kaydı.
  DpExplanationSnapshot? get lastDpExplanation => _lastDpExplanation;

  /// "Neden bu sandık?" açıklamasının gösterilebilir olup olmadığını döner.
  bool get canShowExplanation =>
      _state.difficulty == DifficultyMode.hard && _lastDpExplanation != null;

  /// Verilen [levelNumber] bölümünü mevcut zorluk moduyla başlatır.
  ///
  /// Geçersiz bölüm numaralarında [RangeError] fırlatır ve mevcut durumu
  /// bozmaz.
  void startLevel(int levelNumber) {
    if (_isDisposed) return;

    final nextLevel = _levelGenerator.generate(levelNumber);
    _cancelPendingComputerMove();
    _currentLevel = nextLevel;
    _lastDpExplanation = null;
    _isComputerThinking = false;
    _state = GameState.fromLevel(nextLevel, _state.difficulty);
    _scheduleComputerMoveIfNeeded(notify: false);
    notifyListeners();
  }

  /// Zorluk modunu [mode] olarak günceller ve aynı bölümü sandık dizilimi ile
  /// ilk hamleyi yapan tarafı koruyarak yeniden başlatır.
  void selectMode(DifficultyMode mode) {
    if (_isDisposed) return;

    _cancelPendingComputerMove();
    _strategy = _strategyFactory.create(mode);
    _lastDpExplanation = null;
    _isComputerThinking = false;
    _state = GameState.fromLevel(_currentLevel, mode);
    _scheduleComputerMoveIfNeeded(notify: false);
    notifyListeners();
  }

  /// Mevcut bölümü aynı sandık dizilimi, ilk başlayan taraf ve zorluk moduyla
  /// baştan başlatır.
  void restartLevel() {
    if (_isDisposed) return;

    _cancelPendingComputerMove();
    _lastDpExplanation = null;
    _isComputerThinking = false;
    _state = GameState.fromLevel(_currentLevel, _state.difficulty);
    _scheduleComputerMoveIfNeeded(notify: false);
    notifyListeners();
  }

  /// Oyuncu adına [end] ucundaki sandığı alır.
  ///
  /// Bilgisayar düşünüyorsa, oyun bittiyse veya sıra oyuncuda değilse çağrı
  /// güvenle yok sayılır.
  void playPlayerMove(ChestEnd end) {
    if (_isDisposed ||
        _isComputerThinking ||
        _state.isGameOver ||
        _state.currentTurn != PlayerTurn.player) {
      return;
    }

    _state = _state.applyMove(end);
    if (!_state.isGameOver) {
      _scheduleComputerMoveIfNeeded(notify: false);
    }
    notifyListeners();
  }

  void _scheduleComputerMoveIfNeeded({required bool notify}) {
    if (_isDisposed ||
        _state.isGameOver ||
        _state.currentTurn != PlayerTurn.computer) {
      return;
    }

    final activeSessionId = _sessionId;

    if (_computerMoveDelay == Duration.zero) {
      _executeComputerMove(activeSessionId, notify: notify);
      return;
    }

    _isComputerThinking = true;
    _computerMoveTimer = Timer(_computerMoveDelay, () {
      _executeComputerMove(activeSessionId, notify: true);
    });
  }

  void _executeComputerMove(int expectedSessionId, {required bool notify}) {
    if (_isDisposed ||
        expectedSessionId != _sessionId ||
        _state.isGameOver ||
        _state.currentTurn != PlayerTurn.computer) {
      return;
    }

    final choice = _strategy.chooseMove(_state.chests);
    _lastDpExplanation = _state.difficulty == DifficultyMode.hard
        ? choice.explanation
        : null;
    _state = _state.applyMove(choice.chosenEnd);
    _isComputerThinking = false;
    _computerMoveTimer = null;

    if (notify) {
      notifyListeners();
    }
  }

  void _cancelPendingComputerMove() {
    _sessionId++;
    _computerMoveTimer?.cancel();
    _computerMoveTimer = null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancelPendingComputerMove();
    super.dispose();
  }
}
