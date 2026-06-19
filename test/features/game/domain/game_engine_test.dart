import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:examen3/features/game/domain/game_engine.dart';

void main() {
  group('GameEngine', () {
    test('starts with a visible target inside the board', () {
      final engine = GameEngine(random: Random(1));
      final ready = engine.createReadyState(
        boardSize: const Size(400, 600),
        bestScore: 5,
        recentSessions: const [],
      );

      final started = engine.start(ready);

      expect(started.isPlaying, isTrue);
      expect(started.targetVisible, isTrue);
      expect(started.score, 0);
      expect(started.lives, 5);
      expect(started.targetTopLeft.dx, greaterThanOrEqualTo(18));
      expect(started.targetTopLeft.dy, greaterThanOrEqualTo(18));
      expect(
        started.targetTopLeft.dx + started.targetSize,
        lessThanOrEqualTo(400),
      );
      expect(
        started.targetTopLeft.dy + started.targetSize,
        lessThanOrEqualTo(600),
      );
    });

    test('hitTarget increases score and accelerates the round', () {
      final engine = GameEngine(random: Random(1));
      final ready = engine.createReadyState(
        boardSize: const Size(400, 600),
        bestScore: 2,
        recentSessions: const [],
      );
      final started = engine.start(ready);
      final hit = engine.hitTarget(started);

      expect(hit.score, 1);
      expect(hit.bestScore, 2);
      expect(hit.difficultyTier, 1);
      expect(hit.targetLifetimeMs, lessThan(started.targetLifetimeMs));
      expect(hit.targetVisible, isTrue);
    });

    test('tick can end the game when time expires', () {
      final engine = GameEngine(
        random: Random(1),
        initialLives: 1,
        initialTargetLifetimeMs: 80,
        minimumTargetLifetimeMs: 80,
      );
      final started = engine.start(
        engine.createReadyState(
          boardSize: const Size(300, 500),
          bestScore: 0,
          recentSessions: const [],
        ),
      );

      final over = engine.tick(started, 120);

      expect(over.isGameOver, isTrue);
      expect(over.lives, 0);
      expect(over.targetVisible, isFalse);
    });
  });
}
