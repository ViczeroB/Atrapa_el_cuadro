import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:examen3/features/game/application/game_controller.dart';
import 'package:examen3/features/game/data/game_record_repository.dart';
import 'package:examen3/features/game/data/game_session_record.dart';
import 'package:examen3/features/game/domain/game_engine.dart';
import 'package:examen3/features/game/presentation/home_screen.dart';

class _StaticRepository implements GameRecordRepository {
  _StaticRepository(this.snapshot);

  GameRecordSnapshot snapshot;

  @override
  Future<GameRecordSnapshot> load() async => snapshot;

  @override
  Future<GameRecordSnapshot> saveSession(GameSessionRecord record) async {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('Home screen renders the main entry actions', (tester) async {
    final repository = _StaticRepository(
      GameRecordSnapshot(
        bestScore: 9,
        history: [
          GameSessionRecord(
            playedAt: DateTime(2026, 5, 29, 10, 15),
            score: 9,
            durationMs: 43000,
            maxDifficultyTier: 7,
            remainingLives: 1,
          ),
        ],
      ),
    );
    final controller = GameController(
      repository: repository,
      initialSnapshot: repository.snapshot,
      engine: GameEngine(random: Random(1)),
    );

    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Atrapa'), findsOneWidget);
    expect(find.text('Neon Reflex'), findsOneWidget);
    expect(find.byIcon(Icons.history_rounded), findsOneWidget);
  });
}
