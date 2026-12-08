import 'package:flutter/material.dart';

import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

/// One memorable line, set apart with a thin bar.
class HookLine extends StatelessWidget {
  const HookLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: ochreOf(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: serif(Theme.of(context).textTheme.titleMedium).copyWith(
                fontStyle: FontStyle.italic,
                height: 1.4,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// How often it is recorded, worked out from the number of UK records.
String recordedLabel(int records) {
  if (records >= 20000) return 'Very often recorded';
  if (records >= 8000) return 'Often recorded';
  if (records >= 3000) return 'Fairly often recorded';
  return 'Not often recorded';
}

IconData _factIcon(String label) {
  switch (label) {
    case 'Size':
      return Icons.straighten_rounded;
    case 'Grows on':
      return Icons.park_rounded;
    case 'Smell':
      return Icons.air_rounded;
    default:
      return Icons.visibility_rounded;
  }
}

/// A calm label and value list: size, where it grows, smell, how often seen.
class QuickFacts extends StatelessWidget {
  const QuickFacts(this.species, {super.key});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final rows = [
      ...species.facts,
      QuickFact('Recorded', recordedLabel(species.records)),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_factIcon(rows[i].label),
                      size: 18, color: scheme.primary),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 74,
                    child: Text(
                      rows[i].label,
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    child: Text(rows[i].value, style: text.bodyMedium),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Three short clues, numbered, so the page can be scanned in seconds.
class SpotInThree extends StatelessWidget {
  const SpotInThree(this.clues, {super.key});

  final List<String> clues;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Overline('Spot it in 3'),
        const SizedBox(height: 10),
        for (var i = 0; i < clues.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary.withAlpha(30),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: text.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(clues[i],
                        style: text.bodyLarge?.copyWith(height: 1.35)),
                  ),
                ),
              ],
            ),
          ),
        Text(
          'Clues, not proof. Photograph, do not pick.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
