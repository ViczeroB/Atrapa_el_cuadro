import 'game_session_record.dart';

class GameRecordSnapshot {
  const GameRecordSnapshot({required this.bestScore, required this.history});

  final int bestScore;
  final List<GameSessionRecord> history;

  const GameRecordSnapshot.empty() : bestScore = 0, history = const [];
}

abstract class GameRecordRepository {
  Future<GameRecordSnapshot> load();

  Future<GameRecordSnapshot> saveSession(GameSessionRecord record);
}
