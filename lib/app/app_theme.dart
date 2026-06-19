import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppPalette {
  static const Color background = Color(0xFF050816);
  static const Color backgroundAlt = Color(0xFF0B1530);
  static const Color surface = Color(0xFF111C33);
  static const Color surfaceAlt = Color(0xFF182847);
  static const Color primary = Color(0xFF29D3FF);
  static const Color secondary = Color(0xFFFFB84D);
  static const Color accent = Color(0xFF7CF29B);
  static const Color danger = Color(0xFFFF6B6B);
  static const Color textPrimary = Color(0xFFF4F8FF);
  static const Color textMuted = Color(0xFFB7C5DF);
}

class AppTheme {
  static ThemeData dark() {
    final colorScheme = const ColorScheme.dark(
      primary: AppPalette.primary,
      secondary: AppPalette.secondary,
      tertiary: AppPalette.accent,
      surface: AppPalette.surface,
      error: AppPalette.danger,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onSurface: AppPalette.textPrimary,
      onError: Colors.white,
    );

    final baseTextTheme = GoogleFonts.soraTextTheme(ThemeData.dark().textTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppPalette.background,
      textTheme: baseTextTheme.copyWith(
        displaySmall: baseTextTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          color: AppPalette.textPrimary,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: AppPalette.textMuted,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppPalette.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          backgroundColor: AppPalette.primary,
          foregroundColor: Colors.black,
          textStyle: baseTextTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.textPrimary,
          side: BorderSide(color: Colors.white.withOpacity(0.12)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      iconTheme: const IconThemeData(color: AppPalette.textPrimary),
      cardTheme: CardThemeData(
        color: AppPalette.surface.withOpacity(0.9),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: Colors.white.withOpacity(0.06)),
        ),
      ),
    );
  }
}
