import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models.dart';
import '../pairs.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'species_screen.dart';

/// A list of the pairs people most often mix up. Opens each as a comparison.
class ConfusablesScreen extends ConsumerWidget {
  const ConfusablesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final all = ref.watch(speciesProvider).valueOrNull ?? const <Species>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Easily confused')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Pairs that people often mix up. Tap one to see them side by side. '
            'These are clues, never proof.',
            style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          for (final p in lookalikePairs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PairTile(pair: p, all: all),
            ),
          const SizedBox(height: 8),
          const DisclaimerLine(),
        ],
      ),
    );
  }
}

class _PairTile extends StatelessWidget {
  const _PairTile({required this.pair, required this.all});

  final LookalikePair pair;
  final List<Species> all;

  @override
  Widget build(BuildContext context) {
    final a = findSpecies(all, pair.a);
    final b = findSpecies(all, pair.b);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: a == null || b == null
            ? null
            : () => openCompare(context, pair),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (a != null) _Thumb(a),
              const SizedBox(width: 6),
              Icon(Icons.compare_arrows_rounded,
                  color: scheme.onSurfaceVariant, size: 20),
              const SizedBox(width: 6),
              if (b != null) _Thumb(b),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  pair.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(height: 1.25),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb(this.species);

  final Species species;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 48,
        height: 48,
        child: SpeciesImage(species, radius: 10),
      );
}

Future<void> openCompare(BuildContext context, LookalikePair pair) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => CompareScreen(pair: pair)),
  );
}

/// Two species side by side, with the main clue that separates them.
class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key, required this.pair});

  final LookalikePair pair;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final all = ref.watch(speciesProvider).valueOrNull ?? const <Species>[];
    final a = findSpecies(all, pair.a);
    final b = findSpecies(all, pair.b);
    if (a == null || b == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Compare')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Side by side')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(pair.title, style: serif(text.headlineSmall)),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Side(species: a)),
              const SizedBox(width: 12),
              Expanded(child: _Side(species: b)),
            ],
          ),
          const SizedBox(height: 18),
          _TellApart(text: pair.howToTell),
          const SizedBox(height: 22),
          const Overline('When to look'),
          const SizedBox(height: 8),
          Text(a.common, style: text.labelLarge),
          const SizedBox(height: 4),
          _Season(species: a),
          const SizedBox(height: 10),
          Text(b.common, style: text.labelLarge),
          const SizedBox(height: 4),
          _Season(species: b),
          const SizedBox(height: 22),
          const Overline('Where to look'),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Habitats(species: a)),
              const SizedBox(width: 12),
              Expanded(child: _Habitats(species: b)),
            ],
          ),
          if (a.spot.isNotEmpty || b.spot.isNotEmpty) ...[
            const SizedBox(height: 22),
            const Overline('Spot it in three'),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _Clues(species: a)),
                const SizedBox(width: 12),
                Expanded(child: _Clues(species: b)),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Photograph, do not pick. If you are not sure, leave it where it is.',
            style: text.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 14),
          const DisclaimerLine(),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.species});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => openSpecies(context, species, 'compare-${species.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: SpeciesImage(species, radius: 14),
          ),
          const SizedBox(height: 8),
          Text(species.common, style: serif(text.titleMedium)),
          Text(
            species.scientific,
            style: text.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (species.hazard.isNotEmpty) ...[
            const SizedBox(height: 6),
            HazardBadge(species.hazard),
          ],
          const SizedBox(height: 4),
          Text('Tap for full page',
              style: text.labelSmall?.copyWith(color: scheme.primary)),
        ],
      ),
    );
  }
}

class _TellApart extends StatelessWidget {
  const _TellApart({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Overline('How to tell them apart'),
          const SizedBox(height: 6),
          Text(text,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(height: 1.45)),
          const SizedBox(height: 8),
          Text(
            'Draft, from general knowledge. Still to be checked by an expert.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Season extends StatelessWidget {
  const _Season({required this.species});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (species.months.isEmpty) {
      return Text('Not dated yet',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant));
    }
    return SeasonBar(species);
  }
}

class _Habitats extends StatelessWidget {
  const _Habitats({required this.species});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final line = species.habitats.isNotEmpty
        ? species.habitats.join(', ')
        : species.habitat;
    return Text(
      line.isEmpty ? 'Not noted yet' : line,
      style: text.bodyMedium?.copyWith(
        color: line.isEmpty ? scheme.onSurfaceVariant : null,
      ),
    );
  }
}

class _Clues extends StatelessWidget {
  const _Clues({required this.species});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (species.spot.isEmpty) {
      return Text('Not written yet',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in species.spot)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7, right: 8),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(child: Text(c, style: text.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}

/// A short card on a species page that links to its comparisons.
class OftenConfusedSection extends ConsumerWidget {
  const OftenConfusedSection({super.key, required this.species});

  final Species species;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pairs = pairsFor(species.id);
    if (pairs.isEmpty) return const SizedBox.shrink();
    final all = ref.watch(speciesProvider).valueOrNull ?? const <Species>[];
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Overline('Often confused with'),
        const SizedBox(height: 8),
        for (final p in pairs)
          Builder(builder: (context) {
            final other = findSpecies(all, otherInPair(p, species.id));
            if (other == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => openCompare(context, p),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: SpeciesImage(other, radius: 10),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(other.common,
                                  style:
                                      Theme.of(context).textTheme.titleSmall),
                              Text('Compare side by side',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: scheme.primary)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            color: scheme.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
