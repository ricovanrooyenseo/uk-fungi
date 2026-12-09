import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../life_list.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'species_screen.dart';

enum _Show { all, found, notYet }

/// Your progress through every species, in small steps: one count, the next
/// milestone, a fixed three for the month, and a tick-list by group.
/// Nothing here expires, resets or counts days in a row.
class LifeListScreen extends ConsumerStatefulWidget {
  const LifeListScreen({super.key});

  @override
  ConsumerState<LifeListScreen> createState() => _LifeListScreenState();
}

class _LifeListScreenState extends ConsumerState<LifeListScreen> {
  _Show _show = _Show.all;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(speciesProvider);
    final found = ref.watch(foundIdsProvider);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text('Life list',
            style: serif(TextStyle(color: scheme.primary, fontSize: 20))),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load the species list.\n$e')),
        data: (all) {
          final stats = lifeStats(all, found);
          final three = monthlyThree(all, now);
          final threeDone = three.where((s) => found.contains(s.id)).length;

          final groups = <String, List<Species>>{};
          for (final s in all) {
            groups.putIfAbsent(s.group, () => []).add(s);
          }
          final names = groups.keys.toList()..sort();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: '${stats.found}',
                      style: serif(text.displaySmall)),
                  TextSpan(
                    text: ' of ${stats.total} found',
                    style: text.titleMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ]),
              ),
              const SizedBox(height: 10),
              ThinProgress(value: stats.ratio),
              const SizedBox(height: 8),
              Text(
                stats.complete
                    ? 'Every species on the list is logged.'
                    : (stats.found == 0
                        ? 'Your first find is the first step. Log one from the Checklist or Today.'
                        : 'Next step: ${stats.next} '
                            '(${stats.toNext} to go). No rush.'),
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (three.isNotEmpty) ...[
                const SizedBox(height: 24),
                Overline('${monthFull[now.month - 1]}: your three'),
                const SizedBox(height: 4),
                Text(
                  threeDone == three.length
                      ? 'All ${three.length} done this month. Lovely.'
                      : '$threeDone of ${three.length}. The same three all month, '
                          'so there is something small to finish.',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                for (final s in three)
                  _SpeciesTile(species: s, found: found.contains(s.id), tag: 'life-three'),
              ],
              const SizedBox(height: 24),
              const Overline('By group'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final (v, label) in const [
                    (_Show.all, 'All'),
                    (_Show.found, 'Found'),
                    (_Show.notYet, 'Not yet'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _show == v,
                      onSelected: (_) => setState(() => _show = v),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              for (final g in names)
                _GroupTile(
                  name: g,
                  species: groups[g]!,
                  found: found,
                  show: _show,
                ),
              const SizedBox(height: 16),
              Text(
                'The list counts what you log. It never rewards picking: '
                'photograph, do not pick.',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              const DisclaimerLine(),
            ],
          );
        },
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    required this.name,
    required this.species,
    required this.found,
    required this.show,
  });

  final String name;
  final List<Species> species;
  final Set<String> found;
  final _Show show;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final n = species.where((s) => found.contains(s.id)).length;
    final shown = [
      for (final s in species)
        if (show == _Show.all ||
            (show == _Show.found && found.contains(s.id)) ||
            (show == _Show.notYet && !found.contains(s.id)))
          s,
    ]..sort((a, b) {
        final f = (found.contains(b.id) ? 1 : 0)
            .compareTo(found.contains(a.id) ? 1 : 0);
        return f != 0 ? f : a.common.compareTo(b.common);
      });

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 14),
            childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            title: Text(name, style: text.titleSmall),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: ThinProgress(
                        value: species.isEmpty ? 0 : n / species.length),
                  ),
                  const SizedBox(width: 10),
                  Text('$n/${species.length}', style: text.labelSmall),
                ],
              ),
            ),
            children: [
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    show == _Show.found
                        ? 'Nothing found in this group yet.'
                        : 'Every species in this group is found.',
                    style: text.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              for (final s in shown)
                _SpeciesTile(
                    species: s, found: found.contains(s.id), tag: 'life'),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpeciesTile extends StatelessWidget {
  const _SpeciesTile({
    required this.species,
    required this.found,
    required this.tag,
  });

  final Species species;
  final bool found;
  final String tag;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => openSpecies(context, species, '$tag-${species.id}'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              children: [
                Icon(
                  found
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: found ? scheme.primary : scheme.outline,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(species.common, style: text.titleSmall),
                      Text(
                        species.scientific,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (species.hazard.isNotEmpty) HazardBadge(species.hazard),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A slim, tappable summary that opens the life list. Used on Today and on the
/// Awards tab.
class LifeListStrip extends ConsumerWidget {
  const LifeListStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final all = ref.watch(speciesProvider).valueOrNull;
    if (all == null || all.isEmpty) return const SizedBox.shrink();
    final found = ref.watch(foundIdsProvider);
    final stats = lifeStats(all, found);
    final three = monthlyThree(all, DateTime.now());
    final threeDone = three.where((s) => found.contains(s.id)).length;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const LifeListScreen()),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(Icons.checklist_rounded, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Life list: ${stats.found} of ${stats.total}',
                      style: text.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    ThinProgress(value: stats.ratio),
                    if (three.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'This month: $threeDone of ${three.length}',
                        style: text.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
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
