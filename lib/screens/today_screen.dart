import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../found_button.dart';
import '../habitats.dart';
import '../models.dart';
import '../motion.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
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

    final inSeason = species.where((s) => s.inSeason(now.month)).toList()
      ..sort((a, b) {
        final aFound = found.contains(a.id) ? 1 : 0;
        final bFound = found.contains(b.id) ? 1 : 0;
        if (aFound != bFound) return aFound - bFound;
        if (habitat.isNotEmpty) {
          final aHere = a.habitats.contains(habitat) ? 0 : 1;
          final bHere = b.habitats.contains(habitat) ? 0 : 1;
          if (aHere != bHere) return aHere - bHere;
        }
        if (a.beginner != b.beginner) return a.beginner ? -1 : 1;
        return b.records.compareTo(a.records);
      });
    final picks = inSeason.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        FadeSlideIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Overline('In season · ${monthFull[now.month - 1]}'),
              const SizedBox(height: 6),
              Text(
                picks.isEmpty ? 'Quiet month' : 'Worth looking for',
                style: serif(text.headlineMedium),
              ),
              const SizedBox(height: 4),
              Text(
                habitat.isEmpty
                    ? 'Up to three. No pressure.'
                    : 'Up to three, leaning towards ${habitat.toLowerCase()}.',
                style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const FadeSlideIn(index: 1, child: _HabitatNow()),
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
            child: _SeasonCard(species: picks[i]),
          ),
        const SizedBox(height: 4),
        const DisclaimerLine(),
      ],
    );
  }
}

class _SeasonCard extends ConsumerWidget {
  const _SeasonCard({required this.species});

  final Species species;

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
          Text(
            species.habitat,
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
    return Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(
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
      ),
    );
  }
}
