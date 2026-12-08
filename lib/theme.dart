import 'package:flutter/material.dart';

/// Quiet naturalist palette: warm paper, ink, deep green, one ochre accent.
class AppColors {
  static const paper = Color(0xFFF6F3EC);
  static const ink = Color(0xFF1F2A22);
  static const green = Color(0xFF2F4A3A);
  static const ochre = Color(0xFFA8742F);
  static const line = Color(0xFFDDD7C8);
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
  var scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    brightness: brightness,
    surface: isLight ? AppColors.paper : null,
  );
  if (isLight) {
    scheme = scheme.copyWith(
      primary: AppColors.green,
      onPrimary: Colors.white,
      onSurface: AppColors.ink,
    );
  }
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
  );
}
