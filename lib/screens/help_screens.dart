import 'package:flutter/material.dart';

import '../help_content.dart';
import '../shroom_art.dart';
import '../theme.dart';
import '../widgets.dart';

/// A bottom sheet that explains one question, with drawings where they help.
Future<void> showQuestionHelp(BuildContext context, String step) {
  final info = helpFor(step);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      final text = Theme.of(sheetContext).textTheme;
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(info.title, style: serif(text.titleLarge)),
              const SizedBox(height: 8),
              Text(info.intro,
                  style: text.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant, height: 1.45)),
              if (info.items.isNotEmpty) const SizedBox(height: 14),
              for (final item in info.items)
                HelpRow(item: item),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const GlossaryScreen()),
                  );
                },
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: const Text('All the mushroom words'),
              ),
              const SizedBox(height: 4),
              const DisclaimerLine(),
            ],
          ),
        ),
      );
    },
  );
}

/// One word or answer, with its drawing on the left when it has one.
class HelpRow extends StatelessWidget {
  const HelpRow({super.key, required this.item});

  final HelpItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.art != null) ...[
              ShroomArt(item.art!, size: 72),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.label, style: text.titleSmall),
                  const SizedBox(height: 2),
                  Text(item.text,
                      style: text.bodyMedium?.copyWith(height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A short list of mushroom words in plain English.
class GlossaryScreen extends StatelessWidget {
  const GlossaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text('Mushroom words',
            style: serif(TextStyle(color: scheme.primary, fontSize: 20))),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            'Plain-English meanings of the words used in this app. A draft, '
            'not checked by an expert yet.',
            style: text.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 16),
          for (final item in glossary) HelpRow(item: item),
          const DisclaimerLine(),
        ],
      ),
    );
  }
}
