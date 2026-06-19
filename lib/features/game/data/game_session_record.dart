class GameSessionRecord {
  const GameSessionRecord({
    required this.playedAt,
    required this.score,
    required this.durationMs,
    required this.maxDifficultyTier,
    required this.remainingLives,
  });

  final DateTime playedAt;
  final int score;
  final int durationMs;
  final int maxDifficultyTier;
  final int remainingLives;

  factory GameSessionRecord.fromJson(Map<String, dynamic> json) {
    return GameSessionRecord(
      playedAt: DateTime.parse(json['playedAt'] as String),
      score: json['score'] as int,
      durationMs: json['durationMs'] as int,
      maxDifficultyTier: json['maxDifficultyTier'] as int,
      remainingLives: json['remainingLives'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'playedAt': playedAt.toIso8601String(),
      'score': score,
      'durationMs': durationMs,
      'maxDifficultyTier': maxDifficultyTier,
      'remainingLives': remainingLives,
    };
  }

  String get durationLabel {
    final duration = Duration(milliseconds: durationMs);
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get playedAtLabel {
    final day = playedAt.day.toString().padLeft(2, '0');
    final month = playedAt.month.toString().padLeft(2, '0');
    final hour = playedAt.hour.toString().padLeft(2, '0');
    final minute = playedAt.minute.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
  }
}
