import 'package:flutter/material.dart';

/// Quiet naturalist palette: warm paper, ink, deep green, one ochre accent.
class AppColors {
  static const paper = Color(0xFFF6F3EC);
  static const ink = Color(0xFF1F2A22);
  static const green = Color(0xFF2F4A3A);
  static const ochre = Color(0xFFA8742F);
  static const line = Color(0xFFDDD7C8);

  // Dark mode: a deep green-black, not pure black, with soft off-white ink.
  static const darkSurface = Color(0xFF141A16);
  static const darkInk = Color(0xFFE6E3D8);
  static const darkInkSoft = Color(0xFFB4BBB0);
  static const darkGreen = Color(0xFF9CC4A6);
  static const darkLine = Color(0xFF34403A);
}

/// Hazard label colours. Dark mode uses lighter tones so they stay readable.
Color hazardColor(String hazard, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return switch (hazard) {
    'Deadly' => dark ? const Color(0xFFFF8F86) : const Color(0xFFB3261E),
    'Poisonous' => dark ? const Color(0xFFFFA862) : const Color(0xFFB4570A),
    'Caution' => dark ? const Color(0xFFE4C45C) : const Color(0xFF8A6A12),
    _ => dark ? const Color(0xFFCDB1F3) : const Color(0xFF6B4C9A),
  };
}

/// Serif for names and headings, like a printed field guide. Falls back to the
/// device's default serif where Georgia is not installed.
TextStyle serif(TextStyle? base, {FontWeight? weight}) {
  return (base ?? const TextStyle()).copyWith(
    fontFamily: 'Georgia',
    fontFamilyFallback: const ['Times New Roman', 'Noto Serif', 'serif'],
    fontWeight: weight ?? FontWeight.w700,
    letterSpacing: -0.2,
  );
}

ThemeData buildTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;
  final seeded = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    brightness: brightness,
  );
  final scheme = isLight
      ? seeded.copyWith(
          surface: AppColors.paper,
          primary: AppColors.green,
          onPrimary: Colors.white,
          onSurface: AppColors.ink,
          outlineVariant: AppColors.line,
        )
      : seeded.copyWith(
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkInk,
          onSurfaceVariant: AppColors.darkInkSoft,
          primary: AppColors.darkGreen,
          onPrimary: const Color(0xFF0F2417),
          primaryContainer: const Color(0xFF2B4636),
          onPrimaryContainer: const Color(0xFFD3E8D9),
          secondaryContainer: const Color(0xFF2B4636),
          onSecondaryContainer: const Color(0xFFD3E8D9),
          surfaceContainerLowest: const Color(0xFF0F1411),
          surfaceContainerLow: const Color(0xFF1A211C),
          surfaceContainer: const Color(0xFF1F2822),
          surfaceContainerHigh: const Color(0xFF26302A),
          surfaceContainerHighest: const Color(0xFF2D3830),
          outline: const Color(0xFF7F8B81),
          outlineVariant: AppColors.darkLine,
        );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    dividerColor: scheme.outlineVariant,
  );
}
