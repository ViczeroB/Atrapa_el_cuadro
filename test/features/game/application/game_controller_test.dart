import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:examen3/features/game/application/game_controller.dart';
import 'package:examen3/features/game/data/game_record_repository.dart';
import 'package:examen3/features/game/data/game_session_record.dart';
import 'package:examen3/features/game/domain/game_engine.dart';

class FakeGameRecordRepository implements GameRecordRepository {
  FakeGameRecordRepository(this.snapshot);

  GameRecordSnapshot snapshot;
  final List<GameSessionRecord> savedSessions = <GameSessionRecord>[];

  @override
  Future<GameRecordSnapshot> load() async => snapshot;

  @override
  Future<GameRecordSnapshot> saveSession(GameSessionRecord record) async {
    savedSessions.add(record);
    snapshot = GameRecordSnapshot(
      bestScore: record.score > snapshot.bestScore
          ? record.score
          : snapshot.bestScore,
      history: <GameSessionRecord>[record, ...snapshot.history],
    );
    return snapshot;
  }
}

void main() {
  group('GameController', () {
    test('persists a finished session and refreshes the best score', () async {
      final repository = FakeGameRecordRepository(
        const GameRecordSnapshot.empty(),
      );
      final controller = GameController(
        repository: repository,
        initialSnapshot: const GameRecordSnapshot.empty(),
        engine: GameEngine(
          random: Random(1),
          initialLives: 2,
          initialTargetLifetimeMs: 50,
          minimumTargetLifetimeMs: 50,
        ),
      );

      controller.bindBoard(const Size(300, 400));
      controller.startGame();
      controller.tapTarget();
      controller.advanceForTest(const Duration(milliseconds: 60));
      controller.advanceForTest(const Duration(milliseconds: 60));

      await Future<void>.delayed(Duration.zero);

      expect(controller.state.isGameOver, isTrue);
      expect(repository.savedSessions, hasLength(1));
      expect(repository.savedSessions.single.score, 1);
      expect(controller.state.bestScore, 1);
      expect(controller.state.recentSessions, hasLength(1));
      expect(controller.state.newBestFlash, isTrue);
    });

    test('resetToReady clears the active round without losing history', () {
      final repository = FakeGameRecordRepository(
        const GameRecordSnapshot.empty(),
      );
      final controller = GameController(
        repository: repository,
        initialSnapshot: const GameRecordSnapshot.empty(),
        engine: GameEngine(random: Random(1)),
      );

      controller.bindBoard(const Size(320, 480));
      controller.startGame();
      controller.resetToReady();

      expect(controller.state.isReady, isTrue);
      expect(controller.state.score, 0);
      expect(controller.state.recentSessions, isEmpty);
    });
  });
}
