import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'settings.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await loadSettings();
  runApp(
    ProviderScope(
      overrides: [
        initialThemeModeProvider.overrideWithValue(settings.mode),
        initialOnboardedProvider.overrideWithValue(settings.onboarded),
        initialHighContrastProvider.overrideWithValue(settings.highContrast),
        initialComfortProvider.overrideWithValue(settings.comfort),
      ],
      child: const FungiApp(),
    ),
  );
}

class FungiApp extends ConsumerWidget {
  const FungiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final onboarded = ref.watch(onboardedProvider);
    final highContrast = ref.watch(highContrastProvider);
    final comfort = ref.watch(comfortProvider);
    return MaterialApp(
      title: 'Hollowcap',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light,
          highContrast: highContrast, comfort: comfort),
      darkTheme: buildTheme(Brightness.dark,
          highContrast: highContrast, comfort: comfort),
      themeMode: themeMode,
      // Chrome can briefly report a tiny window while it opens or resizes.
      // Skip drawing then, so layouts never see a zero-width screen.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        // The chosen text size sits on top of the phone's own setting.
        final scaled = comfort.textFactor == 1.0
            ? mq
            : mq.copyWith(
                textScaler: TextScaler.linear(
                  (mq.textScaler.scale(1) * comfort.textFactor)
                      .clamp(1.0, 2.2),
                ),
              );
        return MediaQuery(
          data: scaled,
          child: LayoutBuilder(
            builder: (context, c) {
              if (c.maxWidth < 160 || c.maxHeight < 160) {
                return const SizedBox.shrink();
              }
              return child ?? const SizedBox.shrink();
            },
          ),
        );
      },
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: onboarded
            ? const HomeShell(key: ValueKey('home'))
            : const OnboardingScreen(key: ValueKey('intro')),
      ),
    );
  }
}
