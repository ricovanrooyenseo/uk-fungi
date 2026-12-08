import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models.dart';
import '../motion.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'species_screen.dart';

/// Species labelled Deadly first, then Poisonous, each group in name order.
List<Species> dangerousSpecies(List<Species> all, {bool deadlyOnly = false}) {
  int rank(String h) => h == 'Deadly' ? 0 : 1;
  final list = all
      .where((s) =>
          s.hazard == 'Deadly' || (!deadlyOnly && s.hazard == 'Poisonous'))
      .toList()
    ..sort((a, b) {
      final r = rank(a.hazard).compareTo(rank(b.hazard));
      return r != 0 ? r : a.common.compareTo(b.common);
    });
  return list;
}

/// A horizontal row of the deadly species, used on the intro screen.
class DangerStrip extends StatelessWidget {
  const DangerStrip({super.key, required this.species, this.tagPrefix = 'intro'});

  final List<Species> species;
  final String tagPrefix;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: species.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final s = species[i];
          final tag = '$tagPrefix-${s.id}';
          return SizedBox(
            width: 116,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => openSpecies(context, s, tag),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 108,
                    width: 116,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        SpeciesPhoto(species: s, heroTag: tag),
                        Positioned(
                          left: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: hazardColor('Deadly', Brightness.light),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.priority_high_rounded,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.common,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Full list: Deadly, then Poisonous. Reached from About.
class DangerousScreen extends ConsumerWidget {
  const DangerousScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(speciesProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text('The dangerous ones',
            style: serif(TextStyle(color: scheme.primary, fontSize: 20))),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('Could not load the species list.\n$e')),
        data: (all) {
          final list = dangerousSpecies(all);
          final deadly = list.where((s) => s.hazard == 'Deadly').toList();
          final poisonous = list.where((s) => s.hazard == 'Poisonous').toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              FadeSlideIn(
                child: Text(
                  'Some of these look like ordinary mushrooms, and some can '
                  'kill. Photograph, do not pick. This list is a draft and has '
                  'not been checked by an expert.',
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _Group(title: 'Deadly', items: deadly, offset: 1),
              const SizedBox(height: 20),
              _Group(title: 'Poisonous', items: poisonous, offset: 2),
              const SizedBox(height: 20),
              const DisclaimerLine(),
            ],
          );
        },
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.items, required this.offset});

  final String title;
  final List<Species> items;
  final int offset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Overline('$title (${items.length})'),
        const SizedBox(height: 8),
        for (var i = 0; i < items.length; i++)
          FadeSlideIn(
            index: offset + i,
            child: _DangerRow(items[i]),
          ),
      ],
    );
  }
}

class _DangerRow extends StatelessWidget {
  const _DangerRow(this.s);

  final Species s;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tag = 'danger-${s.id}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => openSpecies(context, s, tag),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: SpeciesPhoto(species: s, heroTag: tag, radius: 10),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.common, style: serif(text.titleMedium)),
                      Text(
                        s.scientific,
                        style: text.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      HazardBadge(s.hazard),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: scheme.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
