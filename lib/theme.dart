import 'package:flutter/material.dart';

import 'settings.dart';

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

/// Set by [buildTheme] when the easy-reading option is on, so [serif] can swap
/// the headline serif for the plainer face. Theme changes rebuild the screens
/// that call it.
bool easyReadFont = false;

const _easyFamily = 'Verdana';
const _easyFallback = ['Tahoma', 'Trebuchet MS', 'Roboto', 'sans-serif'];

/// Serif for names and headings, like a printed field guide. Falls back to the
/// device's default serif where Georgia is not installed. With easy reading on,
/// it uses a plainer, wider face instead.
TextStyle serif(TextStyle? base, {FontWeight? weight}) {
  if (easyReadFont) {
    return (base ?? const TextStyle()).copyWith(
      fontFamily: _easyFamily,
      fontFamilyFallback: _easyFallback,
      fontWeight: weight ?? FontWeight.w700,
      letterSpacing: 0.2,
    );
  }
  return (base ?? const TextStyle()).copyWith(
    fontFamily: 'Georgia',
    fontFamilyFallback: const ['Times New Roman', 'Noto Serif', 'serif'],
    fontWeight: weight ?? FontWeight.w700,
    letterSpacing: -0.2,
  );
}

ThemeData buildTheme(Brightness brightness,
    {bool highContrast = false, Comfort comfort = const Comfort()}) {
  easyReadFont = comfort.easyRead;
  final isLight = brightness == Brightness.light;
  final seeded = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    brightness: brightness,
  );
  ColorScheme scheme;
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
  // Low glare: warmer, dimmer surfaces. High contrast wins if both are on.
  if (comfort.lowGlare && !highContrast) {
    scheme = isLight
        ? scheme.copyWith(
            surface: const Color(0xFFE9E1CD),
            onSurface: const Color(0xFF2A2A22),
            onSurfaceVariant: const Color(0xFF55574A),
            primary: const Color(0xFF3A5444),
            surfaceContainerLowest: const Color(0xFFEFE8D6),
            surfaceContainerLow: const Color(0xFFE1D9C3),
            surfaceContainer: const Color(0xFFDBD3BC),
            surfaceContainerHigh: const Color(0xFFD5CCB5),
            surfaceContainerHighest: const Color(0xFFCFC6AE),
            outlineVariant: const Color(0xFFC4BBA2),
          )
        : scheme.copyWith(
            surface: const Color(0xFF0F0F0C),
            onSurface: const Color(0xFFC9C3B0),
            onSurfaceVariant: const Color(0xFF9A9584),
            primary: const Color(0xFF86AC92),
            surfaceContainerLowest: const Color(0xFF0B0B09),
            surfaceContainerLow: const Color(0xFF161611),
            surfaceContainer: const Color(0xFF1B1B15),
            surfaceContainerHigh: const Color(0xFF21211A),
            surfaceContainerHighest: const Color(0xFF282820),
            outlineVariant: const Color(0xFF2E2E25),
          );
  }

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    dividerColor: scheme.outlineVariant,
    extensions: [AppExtras(highContrast: highContrast)],
  );

  var textTheme = base.textTheme;
  if (comfort.easyRead) {
    TextStyle? open(TextStyle? t) => t?.copyWith(
          fontFamily: _easyFamily,
          fontFamilyFallback: _easyFallback,
          letterSpacing: 0.3,
          wordSpacing: 1.5,
          height: 1.5,
        );
    textTheme = TextTheme(
      displayLarge: open(textTheme.displayLarge),
      displayMedium: open(textTheme.displayMedium),
      displaySmall: open(textTheme.displaySmall),
      headlineLarge: open(textTheme.headlineLarge),
      headlineMedium: open(textTheme.headlineMedium),
      headlineSmall: open(textTheme.headlineSmall),
      titleLarge: open(textTheme.titleLarge),
      titleMedium: open(textTheme.titleMedium),
      titleSmall: open(textTheme.titleSmall),
      bodyLarge: open(textTheme.bodyLarge),
      bodyMedium: open(textTheme.bodyMedium),
      bodySmall: open(textTheme.bodySmall),
      labelLarge: open(textTheme.labelLarge),
      labelMedium: open(textTheme.labelMedium),
      labelSmall: open(textTheme.labelSmall),
    );
  }

  if (!comfort.roomy && !comfort.easyRead) return base;

  const roomySize = Size(64, 56);
  return base.copyWith(
    textTheme: textTheme,
    filledButtonTheme: comfort.roomy
        ? FilledButtonThemeData(
            style: FilledButton.styleFrom(minimumSize: roomySize))
        : null,
    outlinedButtonTheme: comfort.roomy
        ? OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(minimumSize: roomySize))
        : null,
    textButtonTheme: comfort.roomy
        ? TextButtonThemeData(
            style: TextButton.styleFrom(minimumSize: roomySize))
        : null,
    iconButtonTheme: comfort.roomy
        ? IconButtonThemeData(
            style: IconButton.styleFrom(minimumSize: const Size(56, 56)))
        : null,
    listTileTheme: comfort.roomy
        ? const ListTileThemeData(minTileHeight: 68)
        : null,
    navigationBarTheme: comfort.roomy
        ? const NavigationBarThemeData(height: 84)
        : null,
  );
}
