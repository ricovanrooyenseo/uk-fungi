import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/home_shell.dart';
import 'theme.dart';

void main() {
  runApp(const ProviderScope(child: FungiApp()));
}

class FungiApp extends StatelessWidget {
  const FungiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UK Fungi',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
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
      home: const HomeShell(),
    );
  }
}
