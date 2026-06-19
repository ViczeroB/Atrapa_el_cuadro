import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../data/game_record_repository.dart';
import '../domain/game_engine.dart';
import '../domain/game_state.dart';

class GameController extends ChangeNotifier {
  GameController({
    required GameRecordRepository repository,
    required GameRecordSnapshot initialSnapshot,
    GameEngine? engine,
  }) : _repository = repository,
       _engine = engine ?? GameEngine(),
       _state = (engine ?? GameEngine()).createReadyState(
         boardSize: Size.zero,
         bestScore: initialSnapshot.bestScore,
         recentSessions: initialSnapshot.history,
       );

  static const Duration _tickInterval = Duration(milliseconds: 50);

  final GameRecordRepository _repository;
  final GameEngine _engine;

  GameState _state;
  Timer? _timer;
  Size? _boardSize;
  int _sessionBestBeforeStart = 0;
  bool _savingSession = false;

  GameState get state => _state;

  void bindBoard(Size boardSize) {
    if (_boardSize == boardSize) {
      return;
    }

    _boardSize = boardSize;
    _state = _engine.syncBoardSize(_state, boardSize);
    notifyListeners();
  }

  void startGame() {
    if (_boardSize == null || _state.isPlaying) {
      return;
    }

    _sessionBestBeforeStart = _state.bestScore;
    _state = _engine.start(
      _state.copyWith(newBestFlash: false, lastSession: null),
    );
    _beginTimer();
    notifyListeners();
  }

  void restartGame() {
    if (_boardSize == null) {
      return;
    }

    resetToReady();
    startGame();
  }

  void resetToReady() {
    _stopTimer();
    final boardSize = _boardSize ?? _state.boardSize;
    _state = _engine.createReadyState(
      boardSize: boardSize,
      bestScore: _state.bestScore,
      recentSessions: _state.recentSessions,
    );
    notifyListeners();
  }

  void tapTarget() {
    if (!_state.isPlaying) {
      return;
    }

    _state = _engine.hitTarget(_state);
    notifyListeners();
  }

  @visibleForTesting
  void advanceForTest(Duration delta) {
    _advanceBy(delta.inMilliseconds);
  }

  void _beginTimer() {
    _stopTimer();
    _timer = Timer.periodic(
      _tickInterval,
      (_) => _advanceBy(_tickInterval.inMilliseconds),
    );
  }

  void _advanceBy(int deltaMs) {
    if (!_state.isPlaying) {
      return;
    }

    _state = _engine.tick(_state, deltaMs);
    notifyListeners();

    if (_state.isGameOver) {
      _stopTimer();
      unawaited(_persistFinishedSession());
    }
  }

  Future<void> _persistFinishedSession() async {
    if (_savingSession) {
      return;
    }

    _savingSession = true;
    _state = _state.copyWith(savingRecord: true);
    notifyListeners();

    final session = _engine.buildSessionRecord(_state, DateTime.now());
    final snapshot = await _repository.saveSession(session);
    _state = _state.copyWith(
      bestScore: snapshot.bestScore,
      recentSessions: snapshot.history,
      savingRecord: false,
      lastSession: session,
      newBestFlash: session.score > _sessionBestBeforeStart,
    );
    _savingSession = false;
    notifyListeners();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
