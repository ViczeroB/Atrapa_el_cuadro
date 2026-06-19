import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:examen3/features/game/data/game_session_record.dart';
import 'package:examen3/features/game/data/shared_preferences_game_record_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedPreferencesGameRecordRepository', () {
    test('stores the best score and trims history', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPreferencesGameRecordRepository();

      for (var index = 0; index < 13; index++) {
        await repository.saveSession(
          GameSessionRecord(
            playedAt: DateTime(2026, 5, 29, 12, index),
            score: index + 1,
            durationMs: 1000 * (index + 1),
            maxDifficultyTier: index,
            remainingLives: index % 3,
          ),
        );
      }

      final snapshot = await repository.load();

      expect(snapshot.bestScore, 13);
      expect(snapshot.history, hasLength(12));
      expect(snapshot.history.first.score, 13);
      expect(snapshot.history.last.score, 2);
    });

    test('loads empty state when nothing was stored', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPreferencesGameRecordRepository();

      final snapshot = await repository.load();

      expect(snapshot.bestScore, 0);
      expect(snapshot.history, isEmpty);
    });
  });
}
