import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Values read once in main() before the first frame, so the app never flashes
/// the wrong theme or the intro screen. Overridden in main().
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);
final initialOnboardedProvider = Provider<bool>((ref) => true);
final initialHighContrastProvider = Provider<bool>((ref) => false);
final initialComfortProvider = Provider<Comfort>((ref) => const Comfort());

const _themeKey = 'theme_mode_v1';
const _onboardedKey = 'onboarded_v1';
const _contrastKey = 'high_contrast_v1';
const _textSizeKey = 'comfort_text_size_v1';
const _glareKey = 'comfort_low_glare_v1';
const _easyReadKey = 'comfort_easy_read_v1';
const _roomyKey = 'comfort_roomy_v1';

/// Field-comfort choices, kept together because they travel as one.
class Comfort {
  const Comfort({
    this.textSize = 0,
    this.lowGlare = false,
    this.easyRead = false,
    this.roomy = false,
  });

  /// 0 normal, 1 large, 2 larger. Sits on top of the phone's own text size.
  final int textSize;

  /// Softer, warmer, dimmer colours for dusk and tired eyes.
  final bool lowGlare;

  /// A plainer, more open type style with looser spacing.
  final bool easyRead;

  /// Bigger tap targets and taller list rows.
  final bool roomy;

  double get textFactor => switch (textSize) {
        1 => 1.15,
        2 => 1.3,
        _ => 1.0,
      };

  Comfort copyWith({
    int? textSize,
    bool? lowGlare,
    bool? easyRead,
    bool? roomy,
  }) =>
      Comfort(
        textSize: textSize ?? this.textSize,
        lowGlare: lowGlare ?? this.lowGlare,
        easyRead: easyRead ?? this.easyRead,
        roomy: roomy ?? this.roomy,
      );
}

ThemeMode themeModeFromName(String? name) {
  return switch (name) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

/// Reads the saved settings. Never throws: on any problem, defaults are used.
Future<({ThemeMode mode, bool onboarded, bool highContrast, Comfort comfort})>
    loadSettings() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return (
      mode: themeModeFromName(prefs.getString(_themeKey)),
      onboarded: prefs.getBool(_onboardedKey) ?? false,
      highContrast: prefs.getBool(_contrastKey) ?? false,
      comfort: Comfort(
        textSize: (prefs.getInt(_textSizeKey) ?? 0).clamp(0, 2),
        lowGlare: prefs.getBool(_glareKey) ?? false,
        easyRead: prefs.getBool(_easyReadKey) ?? false,
        roomy: prefs.getBool(_roomyKey) ?? false,
      ),
    );
  } catch (_) {
    return (
      mode: ThemeMode.system,
      onboarded: false,
      highContrast: false,
      comfort: const Comfort(),
    );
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

/// Text size, low glare, easy reading and roomier buttons, remembered.
class ComfortNotifier extends Notifier<Comfort> {
  @override
  Comfort build() => ref.read(initialComfortProvider);

  Future<void> setTextSize(int size) async {
    state = state.copyWith(textSize: size.clamp(0, 2));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_textSizeKey, state.textSize);
  }

  Future<void> setLowGlare(bool on) async {
    state = state.copyWith(lowGlare: on);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_glareKey, on);
  }

  Future<void> setEasyRead(bool on) async {
    state = state.copyWith(easyRead: on);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_easyReadKey, on);
  }

  Future<void> setRoomy(bool on) async {
    state = state.copyWith(roomy: on);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_roomyKey, on);
  }
}

final comfortProvider =
    NotifierProvider<ComfortNotifier, Comfort>(ComfortNotifier.new);
