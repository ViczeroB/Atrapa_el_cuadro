import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import '../application/game_controller.dart';
import '../data/game_session_record.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final state = controller.state;
        final history = state.recentSessions;

        return Scaffold(
          appBar: AppBar(title: const Text('Historial local')),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppPalette.background, AppPalette.backgroundAlt],
              ),
            ),
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  _SummaryHeader(
                    bestScore: state.bestScore,
                    totalGames: history.length,
                  ),
                  const SizedBox(height: 20),
                  if (history.isEmpty)
                    const _EmptyHistoryState()
                  else
                    ...history.map(
                      (record) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HistoryTile(
                          record: record,
                          isBest: record.score == state.bestScore,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.bestScore, required this.totalGames});

  final int bestScore;
  final int totalGames;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [
            AppPalette.surface.withOpacity(0.96),
            AppPalette.surfaceAlt.withOpacity(0.92),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _HistoryMetric(
              label: 'Mejor puntaje',
              value: '$bestScore',
              icon: Icons.emoji_events_rounded,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _HistoryMetric(
              label: 'Partidas',
              value: '$totalGames',
              icon: Icons.sports_score_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryMetric extends StatelessWidget {
  const _HistoryMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.04),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppPalette.primary),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppPalette.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppPalette.textMuted),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.record, required this.isBest});

  final GameSessionRecord record;
  final bool isBest;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: AppPalette.surface.withOpacity(0.82),
        border: Border.all(
          color: isBest
              ? AppPalette.secondary.withOpacity(0.38)
              : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: isBest
                    ? const [AppPalette.secondary, AppPalette.primary]
                    : const [AppPalette.surfaceAlt, AppPalette.primary],
              ),
            ),
            child: Center(
              child: Text(
                '${record.score}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Puntaje ${record.score}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppPalette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isBest) ...[
                      const SizedBox(width: 8),
                      const _BestBadge(),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${record.playedAtLabel} · ${record.durationLabel}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppPalette.textMuted),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nivel máximo ${record.maxDifficultyTier} · Vidas restantes ${record.remainingLives}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppPalette.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BestBadge extends StatelessWidget {
  const _BestBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppPalette.secondary.withOpacity(0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppPalette.secondary.withOpacity(0.34)),
      ),
      child: Text(
        'Récord',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppPalette.secondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: AppPalette.surface.withOpacity(0.82),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppPalette.primary.withOpacity(0.2),
                      AppPalette.secondary.withOpacity(0.2),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.history_rounded,
                  color: AppPalette.textPrimary,
                  size: 34,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Historial vacío',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppPalette.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'Jugá una ronda para que acá aparezcan tus resultados, duración y progreso.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppPalette.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
