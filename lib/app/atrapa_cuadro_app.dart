import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../features/game/application/game_controller.dart';
import '../features/game/data/game_record_repository.dart';
import '../features/game/data/shared_preferences_game_record_repository.dart';
import '../features/game/presentation/game_screen.dart';
import '../features/game/presentation/history_screen.dart';
import '../features/game/presentation/home_screen.dart';
import 'app_routes.dart';
import 'app_theme.dart';

class AtrapaCuadroApp extends StatefulWidget {
  const AtrapaCuadroApp({super.key});

  @override
  State<AtrapaCuadroApp> createState() => _AtrapaCuadroAppState();
}

class _AtrapaCuadroAppState extends State<AtrapaCuadroApp> {
  late final Future<_BootstrapBundle> _bootstrapFuture;
  _BootstrapBundle? _bundle;

  @override
  void initState() {
    super.initState();
    _bootstrapFuture = _bootstrap();
  }

  Future<_BootstrapBundle> _bootstrap() async {
    final repository = SharedPreferencesGameRecordRepository();
    final snapshot = await repository.load();
    final controller = GameController(
      repository: repository,
      initialSnapshot: snapshot,
    );
    return _BootstrapBundle(repository: repository, controller: controller);
  }

  @override
  void dispose() {
    _bundle?.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BootstrapBundle>(
      future: _bootstrapFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _LoadingShell();
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark(),
            home: _ErrorShell(error: snapshot.error),
          );
        }

        _bundle ??= snapshot.data!;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Atrapa el Cuadro',
          theme: AppTheme.dark(),
          initialRoute: AppRoutes.home,
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case AppRoutes.game:
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => GameScreen(controller: _bundle!.controller),
                );
              case AppRoutes.history:
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) =>
                      HistoryScreen(controller: _bundle!.controller),
                );
              case AppRoutes.home:
              default:
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => HomeScreen(controller: _bundle!.controller),
                );
            }
          },
        );
      },
    );
  }
}

class _BootstrapBundle {
  const _BootstrapBundle({required this.repository, required this.controller});

  final GameRecordRepository repository;
  final GameController controller;
}

class _LoadingShell extends StatelessWidget {
  const _LoadingShell();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: Scaffold(
        body: Container(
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
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          colors: [
                            AppPalette.primary,
                            AppPalette.secondary,
                            AppPalette.accent,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppPalette.primary.withOpacity(0.3),
                            blurRadius: 32,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.crop_square_rounded,
                        color: Colors.black,
                        size: 42,
                      ),
                    )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .scale(
                      begin: const Offset(0.92, 0.92),
                      end: const Offset(1.04, 1.04),
                      duration: 900.ms,
                    ),
                const SizedBox(height: 18),
                Text(
                  'Atrapa el Cuadro',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppPalette.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ).animate().fadeIn(duration: 280.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: 8),
                Text(
                  'Preparando el campo de juego...',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppPalette.textMuted),
                ).animate().fadeIn(delay: 120.ms, duration: 260.ms),
                const SizedBox(height: 20),
                const SizedBox(
                  width: 180,
                  child: LinearProgressIndicator(minHeight: 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorShell extends StatelessWidget {
  const _ErrorShell({required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 44,
                color: AppPalette.danger,
              ),
              const SizedBox(height: 12),
              Text(
                'No se pudo iniciar el juego',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppPalette.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                error?.toString() ?? 'Error desconocido',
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
