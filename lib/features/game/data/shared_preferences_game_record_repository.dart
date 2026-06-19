import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'game_record_repository.dart';
import 'game_session_record.dart';

class SharedPreferencesGameRecordRepository implements GameRecordRepository {
  SharedPreferencesGameRecordRepository({SharedPreferences? preferences})
    : _preferences = preferences;

  static const String _bestScoreKey = 'atrapa_cuadro_best_score';
  static const String _historyKey = 'atrapa_cuadro_history';
  static const int _maxHistoryItems = 12;

  final SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async {
    return _preferences ?? SharedPreferences.getInstance();
  }

  @override
  Future<GameRecordSnapshot> load() async {
    final prefs = await _prefs;
    final bestScore = prefs.getInt(_bestScoreKey) ?? 0;
    final rawHistory = prefs.getString(_historyKey);

    if (rawHistory == null || rawHistory.isEmpty) {
      return GameRecordSnapshot(bestScore: bestScore, history: const []);
    }

    final decoded = jsonDecode(rawHistory) as List<dynamic>;
    final history = decoded
        .cast<Map<String, dynamic>>()
        .map(GameSessionRecord.fromJson)
        .toList(growable: false);
    final resolvedBest = history.fold<int>(
      bestScore,
      (value, record) => record.score > value ? record.score : value,
    );

    return GameRecordSnapshot(bestScore: resolvedBest, history: history);
  }

  @override
  Future<GameRecordSnapshot> saveSession(GameSessionRecord record) async {
    final prefs = await _prefs;
    final snapshot = await load();
    final updatedHistory = <GameSessionRecord>[record, ...snapshot.history];

    if (updatedHistory.length > _maxHistoryItems) {
      updatedHistory.removeRange(_maxHistoryItems, updatedHistory.length);
    }

    final bestScore = record.score > snapshot.bestScore
        ? record.score
        : snapshot.bestScore;

    await prefs.setInt(_bestScoreKey, bestScore);
    await prefs.setString(
      _historyKey,
      jsonEncode(updatedHistory.map((entry) => entry.toJson()).toList()),
    );

    return GameRecordSnapshot(bestScore: bestScore, history: updatedHistory);
  }
}
