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
    return MaterialApp(
      title: 'UK Fungi',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, highContrast: highContrast),
      darkTheme: buildTheme(Brightness.dark, highContrast: highContrast),
      themeMode: themeMode,
      // Chrome can briefly report a tiny window while it opens or resizes.
      // Skip drawing then, so layouts never see a zero-width screen.
      builder: (context, child) => LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth < 160 || c.maxHeight < 160) {
            return const SizedBox.shrink();
          }
          return child ?? const SizedBox.shrink();
        },
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: onboarded
            ? const HomeShell(key: ValueKey('home'))
            : const OnboardingScreen(key: ValueKey('intro')),
      ),
    );
  }
}
