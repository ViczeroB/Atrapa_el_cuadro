import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../app/app_routes.dart';
import '../../../app/app_theme.dart';
import '../application/game_controller.dart';
import '../domain/game_state.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.controller});

  final GameController controller;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final ConfettiController _confettiController;
  Size? _lastBoardSize;
  bool _recordCelebrated = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
    widget.controller.addListener(_handleControllerUpdate);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerUpdate);
    _confettiController.dispose();
    super.dispose();
  }

  void _handleControllerUpdate() {
    final state = widget.controller.state;
    if (state.newBestFlash && !_recordCelebrated) {
      _recordCelebrated = true;
      _confettiController.play();
    }
    if (!state.newBestFlash) {
      _recordCelebrated = false;
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<bool> _handlePop() async {
    widget.controller.resetToReady();
    return true;
  }

  void _resetAndPopHome() {
    widget.controller.resetToReady();
    if (mounted) {
      Navigator.of(
        context,
      ).popUntil((route) => route.settings.name == AppRoutes.home);
    }
  }

  void _scheduleBoardBind(Size boardSize) {
    if (_lastBoardSize == boardSize) {
      return;
    }

    _lastBoardSize = boardSize;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.bindBoard(boardSize);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handlePop,
      child: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final state = widget.controller.state;

          return Scaffold(
            body: Stack(
              children: [
                const _GameBackground(),
                SafeArea(
                  child: Column(
                    children: [
                      _GameHeader(
                        state: state,
                        onBack: _resetAndPopHome,
                        onHistory: () =>
                            Navigator.of(context).pushNamed(AppRoutes.history),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              _scheduleBoardBind(
                                Size(
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                ),
                              );

                              return AnimatedSwitcher(
                                duration: 220.ms,
                                child: _GameBoard(
                                  key: ValueKey<String>(
                                    '${state.phase.name}-${state.score}-${state.lives}-${state.targetVisible}-${state.difficultyTier}',
                                  ),
                                  state: state,
                                  onStart: widget.controller.startGame,
                                  onTapTarget: widget.controller.tapTarget,
                                  onRetry: widget.controller.restartGame,
                                  onHistory: () => Navigator.of(
                                    context,
                                  ).pushNamed(AppRoutes.history),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    shouldLoop: false,
                    blastDirectionality: BlastDirectionality.explosive,
                    emissionFrequency: 0.06,
                    numberOfParticles: 18,
                    gravity: 0.22,
                    colors: const [
                      AppPalette.primary,
                      AppPalette.secondary,
                      AppPalette.accent,
                      Colors.white,
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GameHeader extends StatelessWidget {
  const _GameHeader({
    required this.state,
    required this.onBack,
    required this.onHistory,
  });

  final GameState state;
  final VoidCallback onBack;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Row(
        children: [
          _RoundIconButton(icon: Icons.arrow_back_rounded, onTap: onBack),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: AppPalette.surface.withOpacity(0.78),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Atrapa el Cuadro',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppPalette.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state.isPlaying
                        ? 'Ronda activa · velocidad ${state.targetLifetimeMs} ms'
                        : 'Listo para empezar',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppPalette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          _RoundIconButton(icon: Icons.history_rounded, onTap: onHistory),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.surface.withOpacity(0.74),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Icon(icon, color: AppPalette.textPrimary),
        ),
      ),
    );
  }
}

class _GameBackground extends StatelessWidget {
  const _GameBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPalette.background,
            AppPalette.backgroundAlt,
            Color(0xFF111B34),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -48,
            top: 120,
            child: _GlowBlob(
              color: AppPalette.primary.withOpacity(0.16),
              size: 180,
            ),
          ),
          Positioned(
            right: -20,
            top: 50,
            child: _GlowBlob(
              color: AppPalette.secondary.withOpacity(0.12),
              size: 140,
            ),
          ),
          Positioned(
            right: 30,
            bottom: 90,
            child: _GlowBlob(
              color: AppPalette.accent.withOpacity(0.12),
              size: 120,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}

class _GameBoard extends StatelessWidget {
  const _GameBoard({
    super.key,
    required this.state,
    required this.onStart,
    required this.onTapTarget,
    required this.onRetry,
    required this.onHistory,
  });

  final GameState state;
  final VoidCallback onStart;
  final VoidCallback onTapTarget;
  final VoidCallback onRetry;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPalette.surface.withOpacity(0.94),
            AppPalette.surfaceAlt.withOpacity(0.84),
            const Color(0xFF0F1C38).withOpacity(0.82),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          children: [
            const _BoardPattern(),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _HudRow(state: state),
                  const SizedBox(height: 14),
                  Expanded(
                    child: Stack(
                      children: [
                        if (state.targetVisible)
                          AnimatedPositioned(
                            duration: 260.ms,
                            curve: Curves.easeOutCubic,
                            left: state.targetTopLeft.dx,
                            top: state.targetTopLeft.dy,
                            child: _TargetSquare(
                              size: state.targetSize,
                              onTap: onTapTarget,
                              pulseKey: ValueKey<String>(
                                '${state.score}-${state.lives}-${state.difficultyTier}',
                              ),
                            ),
                          ),
                        if (state.phase == GamePhase.ready)
                          Center(
                            child: _ReadyOverlay(
                              onStart: onStart,
                              bestScore: state.bestScore,
                              recentSessionsCount: state.recentSessions.length,
                            ),
                          ),
                        if (state.phase == GamePhase.gameOver)
                          Center(
                            child: _GameOverPanel(
                              state: state,
                              onRetry: onRetry,
                              onHistory: onHistory,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HudRow extends StatelessWidget {
  const _HudRow({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 30) / 4;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _HudCard(
              width: cardWidth,
              label: 'Puntaje',
              value: '${state.score}',
              icon: Icons.bolt_rounded,
              accent: AppPalette.primary,
            ),
            _HudCard(
              width: cardWidth,
              label: 'Vidas',
              value: '${state.lives}',
              icon: Icons.favorite_rounded,
              accent: AppPalette.danger,
            ),
            _HudCard(
              width: cardWidth,
              label: 'Récord',
              value: '${state.bestScore}',
              icon: Icons.emoji_events_rounded,
              accent: AppPalette.secondary,
            ),
            _HudCard(
              width: cardWidth,
              label: 'Velocidad',
              value: '${state.targetLifetimeMs} ms',
              icon: Icons.speed_rounded,
              accent: AppPalette.accent,
            ),
          ],
        );
      },
    );
  }
}

class _HudCard extends StatelessWidget {
  const _HudCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final double width;
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white.withOpacity(0.04),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: accent),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppPalette.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppPalette.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetSquare extends StatelessWidget {
  const _TargetSquare({
    required this.size,
    required this.onTap,
    required this.pulseKey,
  });

  final double size;
  final VoidCallback onTap;
  final ValueKey<String> pulseKey;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('target-square'),
      onTap: onTap,
      child:
          Container(
                key: pulseKey,
                width: size,
                height: size,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size * 0.24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF95F4FF),
                      AppPalette.primary,
                      AppPalette.accent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppPalette.primary.withOpacity(0.42),
                      blurRadius: 26,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: AppPalette.accent.withOpacity(0.22),
                      blurRadius: 42,
                      spreadRadius: 12,
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                    width: 1.2,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(size * 0.24),
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withOpacity(0.36),
                              Colors.transparent,
                            ],
                            center: const Alignment(-0.55, -0.75),
                            radius: 0.82,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Container(
                        width: size * 0.34,
                        height: size * 0.34,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(size * 0.12),
                          color: Colors.black.withOpacity(0.14),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.42),
                            width: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
              .animate(key: pulseKey)
              .fadeIn(duration: 140.ms)
              .scale(
                begin: const Offset(0.72, 0.72),
                end: const Offset(1, 1),
                duration: 180.ms,
              ),
    );
  }
}

class _ReadyOverlay extends StatelessWidget {
  const _ReadyOverlay({
    required this.onStart,
    required this.bestScore,
    required this.recentSessionsCount,
  });

  final VoidCallback onStart;
  final int bestScore;
  final int recentSessionsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: AppPalette.background.withOpacity(0.78),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppPalette.primary, AppPalette.secondary],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppPalette.primary.withOpacity(0.3),
                  blurRadius: 18,
                ),
              ],
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: Colors.black,
              size: 38,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Toque listo',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppPalette.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Presioná jugar y el primer objetivo aparecerá enseguida. Cuanto más rápido reacciones, más difícil se vuelve.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppPalette.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _MiniStat(label: 'Récord', value: '$bestScore'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStat(
                  label: 'Historial',
                  value: '$recentSessionsCount',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Comenzar'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(0.04),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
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

class _GameOverPanel extends StatelessWidget {
  const _GameOverPanel({
    required this.state,
    required this.onRetry,
    required this.onHistory,
  });

  final GameState state;
  final VoidCallback onRetry;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final session = state.lastSession;
    return Container(
      width: 360,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: AppPalette.background.withOpacity(0.84),
        border: Border.all(
          color: state.newBestFlash
              ? AppPalette.secondary.withOpacity(0.38)
              : Colors.white.withOpacity(0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.28),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: state.newBestFlash
                    ? const [AppPalette.secondary, AppPalette.primary]
                    : const [AppPalette.danger, AppPalette.secondary],
              ),
            ),
            child: const Icon(
              Icons.sports_esports_rounded,
              color: Colors.black,
              size: 38,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            state.newBestFlash ? 'Nuevo récord' : 'Juego terminado',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppPalette.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ResultMini(label: 'Puntaje', value: '${state.score}'),
              const SizedBox(width: 10),
              _ResultMini(
                label: 'Duración',
                value: session == null ? '--' : session.durationLabel,
              ),
              const SizedBox(width: 10),
              _ResultMini(label: 'Nivel', value: '${state.difficultyTier}'),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            session == null
                ? 'Intentá otra partida para registrar tus estadísticas locales.'
                : 'Tu resultado quedó guardado en el historial local.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppPalette.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onHistory,
                  child: const Text('Historial'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Reintentar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultMini extends StatelessWidget {
  const _ResultMini({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.05),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppPalette.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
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

class _BoardPattern extends StatelessWidget {
  const _BoardPattern();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BoardPatternPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _BoardPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;

    for (var x = 0.0; x <= size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y <= size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final glowPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [AppPalette.primary.withOpacity(0.16), Colors.transparent],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.2, size.height * 0.12),
              radius: size.shortestSide * 0.55,
            ),
          );
    canvas.drawRect(Offset.zero & size, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
