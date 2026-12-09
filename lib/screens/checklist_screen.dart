import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../habitats.dart';
import '../models.dart';
import '../motion.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'identify_screen.dart';
import 'species_screen.dart';

/// The life list as a picture grid. Found species are in full colour with a
/// tick; unfound ones are soft, never red or empty.
class ChecklistScreen extends ConsumerStatefulWidget {
  const ChecklistScreen({super.key, required this.species});

  final List<Species> species;

  @override
  ConsumerState<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends ConsumerState<ChecklistScreen> {
  bool _inSeason = false;
  bool _notFound = false;
  bool _beginner = false;
  bool _here = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final found = ref.watch(foundIdsProvider);
    final habitat = ref.watch(habitatNowProvider);
    final month = DateTime.now().month;
    final q = _query.trim().toLowerCase();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // Deadly and poisonous species are never hidden by the habitat filter.
    bool fitsHere(Species s) =>
        s.habitats.contains(habitat) ||
        s.hazard == 'Deadly' ||
        s.hazard == 'Poisonous';
    final hereCount =
        habitat.isEmpty ? 0 : widget.species.where(fitsHere).length;
    final useHere = _here && habitat.isNotEmpty;

    final shown = widget.species.where((s) {
      if (useHere && !fitsHere(s)) return false;
      if (_inSeason && !s.inSeason(month)) return false;
      if (_notFound && found.contains(s.id)) return false;
      if (_beginner && !s.beginner) return false;
      if (q.isNotEmpty &&
          !s.common.toLowerCase().contains(q) &&
          !s.scientific.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();

    final total = widget.species.length;
    final count = found.length;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('$count', style: serif(text.displaySmall)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        count == 0
                            ? 'found. Your first find starts the list.'
                            : 'found of $total species',
                        style: text.bodyLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ThinProgress(value: total == 0 ? 0 : count / total),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: 'Search by name',
                filled: true,
                fillColor: scheme.surfaceContainerHigh,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Material(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const IdentifyScreen()),
                ),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.manage_search_rounded,
                          color: scheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('What could this be?',
                                style: text.titleSmall),
                            Text(
                              'Found something? Narrow it down by place, '
                              'cap, gills and more',
                              style: text.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant),
                            ),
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
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _chip('In season', _inSeason, (v) => setState(() => _inSeason = v)),
                const SizedBox(width: 8),
                _chip('Not found yet', _notFound, (v) => setState(() => _notFound = v)),
                const SizedBox(width: 8),
                _chip('Beginner picks', _beginner, (v) => setState(() => _beginner = v)),
                if (habitat.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _chip('Matches here ($hereCount)', _here,
                      (v) => setState(() => _here = v)),
                ],
              ],
            ),
          ),
        ),
        if (shown.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('Nothing matches. Try clearing a filter.')),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.9,
              ),
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final s = shown[i];
                return FadeSlideIn(
                  index: i % 8,
                  child: _SpeciesTile(
                    species: s,
                    found: found.contains(s.id),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _chip(String label, bool selected, ValueChanged<bool> onSelected) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onSelected: onSelected,
    );
  }
}

class _SpeciesTile extends StatelessWidget {
  const _SpeciesTile({required this.species, required this.found});

  final Species species;
  final bool found;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tag = 'list-${species.id}';

    return GestureDetector(
      onTap: () => openSpecies(context, species, tag),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: found ? 1 : 0.78,
            child: SpeciesPhoto(species: species, heroTag: tag, radius: 12),
          ),
          // Name sits on a soft dark fade so it reads over any picture.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 22, 10, 9),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xB3000000)],
                  ),
                ),
                child: Text(
                  species.common,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: serif(
                    const TextStyle(color: Colors.white, fontSize: 14.5, height: 1.15),
                  ),
                ),
              ),
            ),
          ),
          if (species.hazard.isNotEmpty)
            Positioned(left: 8, top: 8, child: _HazardDot(species.hazard)),
          Positioned(
            right: 8,
            top: 8,
            child: AnimatedScale(
              scale: found ? 1 : 0,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded, size: 15, color: scheme.onPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HazardDot extends StatelessWidget {
  const _HazardDot(this.hazard);

  final String hazard;

  @override
  Widget build(BuildContext context) {
    // The dot sits on a photo, so it keeps the stronger light-mode tones.
    final color = hazardColor(hazard, Brightness.light);
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: const Icon(Icons.priority_high_rounded, size: 14, color: Colors.white),
    );
  }
}
