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

/// Marks the theme as high contrast, so widgets can pick stronger colours.
class AppExtras extends ThemeExtension<AppExtras> {
  const AppExtras({required this.highContrast});

  final bool highContrast;

  @override
  AppExtras copyWith({bool? highContrast}) =>
      AppExtras(highContrast: highContrast ?? this.highContrast);

  @override
  AppExtras lerp(ThemeExtension<AppExtras>? other, double t) =>
      other is AppExtras ? (t < 0.5 ? this : other) : this;
}

bool isHighContrast(BuildContext context) =>
    Theme.of(context).extension<AppExtras>()?.highContrast ?? false;

/// The ochre accent, adjusted so it stays readable on light, dark and
/// high-contrast backgrounds.
Color ochreOf(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final hc = isHighContrast(context);
  if (dark) return hc ? const Color(0xFFF2C46D) : const Color(0xFFD4A257);
  return hc ? const Color(0xFF6E4608) : AppColors.ochre;
}

/// Hazard label colours. Dark mode uses lighter tones, and high contrast uses
/// the strongest tones, so labels stay readable.
Color hazardColor(String hazard, Brightness brightness,
    {bool highContrast = false}) {
  final dark = brightness == Brightness.dark;
  if (highContrast) {
    return switch (hazard) {
      'Deadly' => dark ? const Color(0xFFFFB3AD) : const Color(0xFF8A0F08),
      'Poisonous' => dark ? const Color(0xFFFFC48F) : const Color(0xFF8F3F00),
      'Caution' => dark ? const Color(0xFFF2D87A) : const Color(0xFF5E4800),
      _ => dark ? const Color(0xFFE2CCFF) : const Color(0xFF4E2F7C),
    };
  }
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

ThemeData buildTheme(Brightness brightness, {bool highContrast = false}) {
  final isLight = brightness == Brightness.light;
  final seeded = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    brightness: brightness,
  );
  final ColorScheme scheme;
  if (isLight && !highContrast) {
    scheme = seeded.copyWith(
      surface: AppColors.paper,
      primary: AppColors.green,
      onPrimary: Colors.white,
      onSurface: AppColors.ink,
      outlineVariant: AppColors.line,
    );
  } else if (isLight) {
    scheme = seeded.copyWith(
      surface: Colors.white,
      onSurface: Colors.black,
      onSurfaceVariant: const Color(0xFF2B3A30),
      primary: const Color(0xFF123D28),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFCFE3D6),
      onPrimaryContainer: const Color(0xFF0B2417),
      secondaryContainer: const Color(0xFFCFE3D6),
      onSecondaryContainer: const Color(0xFF0B2417),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF2F4F1),
      surfaceContainer: const Color(0xFFECEFEB),
      surfaceContainerHigh: const Color(0xFFE4E8E3),
      surfaceContainerHighest: const Color(0xFFDADFD9),
      outline: const Color(0xFF3A4A40),
      outlineVariant: const Color(0xFF6B7A70),
    );
  } else if (!highContrast) {
    scheme = seeded.copyWith(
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
  } else {
    scheme = seeded.copyWith(
      surface: Colors.black,
      onSurface: Colors.white,
      onSurfaceVariant: const Color(0xFFE1E7DF),
      primary: const Color(0xFFBDE8CB),
      onPrimary: const Color(0xFF06190F),
      primaryContainer: const Color(0xFF1F3F2D),
      onPrimaryContainer: Colors.white,
      secondaryContainer: const Color(0xFF1F3F2D),
      onSecondaryContainer: Colors.white,
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: const Color(0xFF0D110E),
      surfaceContainer: const Color(0xFF141A16),
      surfaceContainerHigh: const Color(0xFF1B231E),
      surfaceContainerHighest: const Color(0xFF232D26),
      outline: const Color(0xFFC5CFC7),
      outlineVariant: const Color(0xFF8D9A91),
    );
  }
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    dividerColor: scheme.outlineVariant,
    extensions: [AppExtras(highContrast: highContrast)],
  );
}
