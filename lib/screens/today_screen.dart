import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../found_button.dart';
import '../habitats.dart';
import '../models.dart';
import '../motion.dart';
import '../providers.dart';
import '../theme.dart';
import '../today_picks.dart';
import '../widgets.dart';
import 'coming_up_screen.dart';
import 'compare_screen.dart';
import 'life_list_screen.dart';
import 'species_screen.dart';

/// A short, calm page: up to three species in season now.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key, required this.species});

  final List<Species> species;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final found = ref.watch(foundIdsProvider);
    final habitat = ref.watch(habitatNowProvider);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final shuffle = ref.watch(todayShuffleProvider);
    // A new set each day, and again each time "Show different ones" is tapped.
    final seed = (now.year - 2020) * 372 + now.month * 31 + now.day + shuffle * 977;
    final picks = pickToday(
      all: species,
      month: now.month,
      found: found,
      habitat: habitat,
      seed: seed,
    );
    final dated = picks.where((p) => p.seasonKnown).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        FadeSlideIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Overline('In season · ${monthFull[now.month - 1]}'),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Coming up: what is in season next',
                    icon: const Icon(Icons.event_outlined),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const ComingUpScreen()),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filledTonal(
                    tooltip: 'Easily confused: look-alikes side by side',
                    icon: const Icon(Icons.compare_arrows_rounded),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const ConfusablesScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                picks.isEmpty ? 'Quiet month' : 'Worth looking for',
                style: serif(text.headlineMedium),
              ),
              // Only said when something needs explaining. No filler line.
              if (dated < picks.length) ...[
                const SizedBox(height: 4),
                Text(
                  dated == 0
                      ? 'No recorded season this month, so these are common '
                          'species to look out for.'
                      : 'Only $dated ${dated == 1 ? 'has' : 'have'} a recorded '
                          'season this month. The rest are species we have not '
                          'dated yet.',
                  style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        const FadeSlideIn(index: 1, child: LifeListStrip()),
        const SizedBox(height: 14),
        FadeSlideIn(
          index: 1,
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const _HabitatNow(),
              TextButton.icon(
                onPressed: () => ref.read(todayShuffleProvider.notifier).next(),
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                label: const Text('Show different ones'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (picks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Nothing from the detailed species is in season right now. '
              'Have a look through the Checklist.',
              style: text.bodyLarge,
            ),
          ),
        for (var i = 0; i < picks.length; i++)
          FadeSlideIn(
            index: i + 1,
            child: _SeasonCard(
              species: picks[i].species,
              seasonKnown: picks[i].seasonKnown,
            ),
          ),
        const SizedBox(height: 4),
        const DisclaimerLine(),
      ],
    );
  }
}

class _SeasonCard extends ConsumerWidget {
  const _SeasonCard({required this.species, required this.seasonKnown});

  final Species species;
  final bool seasonKnown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tag = 'today-${species.id}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => openSpecies(context, species, tag),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: SpeciesPhoto(species: species, heroTag: tag, radius: 14),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(species.common, style: serif(text.titleLarge)),
              ),
              HazardBadge(species.hazard),
            ],
          ),
          Text(
            species.scientific,
            style: text.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          if (!seasonKnown)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'Season not recorded yet',
                style: text.labelMedium?.copyWith(color: ochreOf(context)),
              ),
            ),
          Text(
            species.habitat.isNotEmpty
                ? species.habitat
                : (species.note.isNotEmpty
                    ? species.note
                    : species.habitats.join(' · ')),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium,
          ),
          const SizedBox(height: 12),
          FoundItButton(species: species),
        ],
      ),
    );
  }
}

/// One optional tap to say where you are. New finds are tagged with it.
class _HabitatNow extends ConsumerWidget {
  const _HabitatNow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitat = ref.watch(habitatNowProvider);
    final scheme = Theme.of(context).colorScheme;
    final set = habitat.isNotEmpty;
    return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: set ? scheme.primary : scheme.onSurfaceVariant,
          side: BorderSide(color: set ? scheme.primary : scheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        icon: Icon(habitatIcon(habitat), size: 18),
        label: Text(set ? habitat : 'Where are you? (optional)'),
        onPressed: () async {
          final pick = await pickHabitat(context, habitat);
          if (pick != null) {
            ref.read(habitatNowProvider.notifier).set(pick);
          }
        },
    );
  }
}
