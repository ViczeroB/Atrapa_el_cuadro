import 'package:flutter/material.dart';

import '../data/game_session_record.dart';

enum GamePhase { ready, playing, gameOver }

class GameState {
  const GameState({
    required this.phase,
    required this.boardSize,
    required this.targetTopLeft,
    required this.targetSize,
    required this.targetVisible,
    required this.score,
    required this.lives,
    required this.bestScore,
    required this.targetLifetimeMs,
    required this.elapsedSinceSpawnMs,
    required this.sessionElapsedMs,
    required this.difficultyTier,
    required this.savingRecord,
    required this.newBestFlash,
    required this.recentSessions,
    this.lastSession,
  });

  static const Object _unset = Object();

  final GamePhase phase;
  final Size boardSize;
  final Offset targetTopLeft;
  final double targetSize;
  final bool targetVisible;
  final int score;
  final int lives;
  final int bestScore;
  final int targetLifetimeMs;
  final int elapsedSinceSpawnMs;
  final int sessionElapsedMs;
  final int difficultyTier;
  final bool savingRecord;
  final bool newBestFlash;
  final List<GameSessionRecord> recentSessions;
  final GameSessionRecord? lastSession;

  bool get isReady => phase == GamePhase.ready;
  bool get isPlaying => phase == GamePhase.playing;
  bool get isGameOver => phase == GamePhase.gameOver;

  GameState copyWith({
    GamePhase? phase,
    Size? boardSize,
    Offset? targetTopLeft,
    double? targetSize,
    bool? targetVisible,
    int? score,
    int? lives,
    int? bestScore,
    int? targetLifetimeMs,
    int? elapsedSinceSpawnMs,
    int? sessionElapsedMs,
    int? difficultyTier,
    bool? savingRecord,
    bool? newBestFlash,
    List<GameSessionRecord>? recentSessions,
    Object? lastSession = _unset,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      boardSize: boardSize ?? this.boardSize,
      targetTopLeft: targetTopLeft ?? this.targetTopLeft,
      targetSize: targetSize ?? this.targetSize,
      targetVisible: targetVisible ?? this.targetVisible,
      score: score ?? this.score,
      lives: lives ?? this.lives,
      bestScore: bestScore ?? this.bestScore,
      targetLifetimeMs: targetLifetimeMs ?? this.targetLifetimeMs,
      elapsedSinceSpawnMs: elapsedSinceSpawnMs ?? this.elapsedSinceSpawnMs,
      sessionElapsedMs: sessionElapsedMs ?? this.sessionElapsedMs,
      difficultyTier: difficultyTier ?? this.difficultyTier,
      savingRecord: savingRecord ?? this.savingRecord,
      newBestFlash: newBestFlash ?? this.newBestFlash,
      recentSessions: recentSessions ?? this.recentSessions,
      lastSession: identical(lastSession, _unset)
          ? this.lastSession
          : lastSession as GameSessionRecord?,
    );
  }
}
