import 'dart:math';

import 'package:flutter/material.dart';

import '../data/game_session_record.dart';
import 'game_state.dart';

class GameEngine {
  GameEngine({
    Random? random,
    this.initialLives = 5,
    this.initialTargetLifetimeMs = 1500,
    this.minimumTargetLifetimeMs = 550,
    this.speedDecayFactor = 0.92,
    this.boardPadding = 18,
  }) : _random = random ?? Random();

  final Random _random;
  final int initialLives;
  final int initialTargetLifetimeMs;
  final int minimumTargetLifetimeMs;
  final double speedDecayFactor;
  final double boardPadding;

  GameState createReadyState({
    required Size boardSize,
    required int bestScore,
    required List<GameSessionRecord> recentSessions,
  }) {
    final targetSize = _targetSizeFor(boardSize, difficultyTier: 0);
    return GameState(
      phase: GamePhase.ready,
      boardSize: boardSize,
      targetTopLeft: Offset.zero,
      targetSize: targetSize,
      targetVisible: false,
      score: 0,
      lives: initialLives,
      bestScore: bestScore,
      targetLifetimeMs: initialTargetLifetimeMs,
      elapsedSinceSpawnMs: 0,
      sessionElapsedMs: 0,
      difficultyTier: 0,
      savingRecord: false,
      newBestFlash: false,
      recentSessions: recentSessions,
    );
  }

  GameState syncBoardSize(GameState state, Size boardSize) {
    final targetSize = _targetSizeFor(
      boardSize,
      difficultyTier: state.difficultyTier,
    );
    final targetTopLeft = state.targetVisible
        ? _clampTargetOffset(
            boardSize: boardSize,
            targetSize: targetSize,
            targetTopLeft: state.targetTopLeft,
          )
        : Offset.zero;

    return state.copyWith(
      boardSize: boardSize,
      targetSize: targetSize,
      targetTopLeft: targetTopLeft,
    );
  }

  GameState start(GameState state) {
    final targetSize = _targetSizeFor(state.boardSize, difficultyTier: 0);
    return state.copyWith(
      phase: GamePhase.playing,
      score: 0,
      lives: initialLives,
      targetVisible: true,
      targetSize: targetSize,
      targetTopLeft: _nextTargetTopLeft(state.boardSize, targetSize),
      targetLifetimeMs: initialTargetLifetimeMs,
      elapsedSinceSpawnMs: 0,
      sessionElapsedMs: 0,
      difficultyTier: 0,
      newBestFlash: false,
      lastSession: null,
    );
  }

  GameState hitTarget(GameState state) {
    if (!state.isPlaying || !state.targetVisible) {
      return state;
    }

    final nextScore = state.score + 1;
    final nextDifficultyTier = state.difficultyTier + 1;
    final nextLifetime = _targetLifetimeForTier(nextDifficultyTier);
    final nextTargetSize = _targetSizeFor(
      state.boardSize,
      difficultyTier: nextDifficultyTier,
    );

    return state.copyWith(
      score: nextScore,
      bestScore: nextScore > state.bestScore ? nextScore : state.bestScore,
      difficultyTier: nextDifficultyTier,
      targetLifetimeMs: nextLifetime,
      elapsedSinceSpawnMs: 0,
      targetSize: nextTargetSize,
      targetTopLeft: _nextTargetTopLeft(state.boardSize, nextTargetSize),
      targetVisible: true,
    );
  }

  GameState tick(GameState state, int deltaMs) {
    if (!state.isPlaying) {
      return state;
    }

    final nextElapsedSinceSpawnMs = state.elapsedSinceSpawnMs + deltaMs;
    final nextSessionElapsedMs = state.sessionElapsedMs + deltaMs;

    if (nextElapsedSinceSpawnMs < state.targetLifetimeMs) {
      return state.copyWith(
        elapsedSinceSpawnMs: nextElapsedSinceSpawnMs,
        sessionElapsedMs: nextSessionElapsedMs,
      );
    }

    return missTarget(
      state.copyWith(
        elapsedSinceSpawnMs: nextElapsedSinceSpawnMs,
        sessionElapsedMs: nextSessionElapsedMs,
      ),
    );
  }

  GameState missTarget(GameState state) {
    if (!state.isPlaying) {
      return state;
    }

    final remainingLives = state.lives - 1;
    if (remainingLives <= 0) {
      return state.copyWith(
        phase: GamePhase.gameOver,
        lives: 0,
        targetVisible: false,
      );
    }

    final nextTargetSize = _targetSizeFor(
      state.boardSize,
      difficultyTier: state.difficultyTier,
    );
    return state.copyWith(
      lives: remainingLives,
      targetVisible: true,
      targetSize: nextTargetSize,
      targetTopLeft: _nextTargetTopLeft(state.boardSize, nextTargetSize),
      elapsedSinceSpawnMs: 0,
    );
  }

  GameSessionRecord buildSessionRecord(GameState state, DateTime playedAt) {
    return GameSessionRecord(
      playedAt: playedAt,
      score: state.score,
      durationMs: state.sessionElapsedMs,
      maxDifficultyTier: state.difficultyTier,
      remainingLives: state.lives,
    );
  }

  double _targetSizeFor(Size boardSize, {required int difficultyTier}) {
    final shortestSide = boardSize.shortestSide;
    final rawSize = shortestSide * (0.18 - (difficultyTier * 0.003));
    return rawSize.clamp(70.0, 108.0);
  }

  int _targetLifetimeForTier(int difficultyTier) {
    final lifetime =
        (initialTargetLifetimeMs * pow(speedDecayFactor, difficultyTier))
            .round();
    return lifetime < minimumTargetLifetimeMs
        ? minimumTargetLifetimeMs
        : lifetime;
  }

  Offset _nextTargetTopLeft(Size boardSize, double targetSize) {
    final maxX = max(boardPadding, boardSize.width - targetSize - boardPadding);
    final maxY = max(
      boardPadding,
      boardSize.height - targetSize - boardPadding,
    );
    final x = boardPadding + (_random.nextDouble() * (maxX - boardPadding));
    final y = boardPadding + (_random.nextDouble() * (maxY - boardPadding));
    return Offset(x, y);
  }

  Offset _clampTargetOffset({
    required Size boardSize,
    required double targetSize,
    required Offset targetTopLeft,
  }) {
    final maxX = max(boardPadding, boardSize.width - targetSize - boardPadding);
    final maxY = max(
      boardPadding,
      boardSize.height - targetSize - boardPadding,
    );
    return Offset(
      targetTopLeft.dx.clamp(boardPadding, maxX),
      targetTopLeft.dy.clamp(boardPadding, maxY),
    );
  }
}
