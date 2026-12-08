import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Values read once in main() before the first frame, so the app never flashes
/// the wrong theme or the intro screen. Overridden in main().
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);
final initialOnboardedProvider = Provider<bool>((ref) => true);
final initialHighContrastProvider = Provider<bool>((ref) => false);

const _themeKey = 'theme_mode_v1';
const _onboardedKey = 'onboarded_v1';
const _contrastKey = 'high_contrast_v1';

ThemeMode themeModeFromName(String? name) {
  return switch (name) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

/// Reads the saved settings. Never throws: on any problem, defaults are used.
Future<({ThemeMode mode, bool onboarded, bool highContrast})>
    loadSettings() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return (
      mode: themeModeFromName(prefs.getString(_themeKey)),
      onboarded: prefs.getBool(_onboardedKey) ?? false,
      highContrast: prefs.getBool(_contrastKey) ?? false,
    );
  } catch (_) {
    return (mode: ThemeMode.system, onboarded: false, highContrast: false);
  }
}

/// System / Light / Dark, remembered on the device.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(initialThemeModeProvider);

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Whether the first-run intro has been seen.
class OnboardedNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(initialOnboardedProvider);

  Future<void> complete() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardedKey, true);
  }
}

final onboardedProvider =
    NotifierProvider<OnboardedNotifier, bool>(OnboardedNotifier.new);

/// Stronger text, borders and warning colours, for light and dark.
class HighContrastNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(initialHighContrastProvider);

  Future<void> set(bool on) async {
    state = on;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_contrastKey, on);
  }
}

final highContrastProvider =
    NotifierProvider<HighContrastNotifier, bool>(HighContrastNotifier.new);
