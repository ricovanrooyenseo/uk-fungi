import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../found_button.dart';
import '../models.dart';
import '../pairs.dart';
import '../motion.dart';
import '../quick_notes.dart';
import '../read_more.dart';
import '../theme.dart';
import '../widgets.dart';
import 'compare_screen.dart';
import 'photo_viewer.dart';

/// Opens a species with a soft fade, while its picture grows from the tile.
Future<void> openSpecies(BuildContext context, Species s, String heroTag) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, __, ___) => SpeciesScreen(s, heroTag: heroTag),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: child,
      ),
    ),
  );
}

class SpeciesScreen extends ConsumerWidget {
  const SpeciesScreen(this.species, {super.key, required this.heroTag});

  final Species species;
  final String heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hasWarning = species.hazard == 'Deadly' ||
        species.hazard == 'Poisonous' ||
        species.hazard == 'Caution' ||
        species.lookalikes.isNotEmpty;
    final warningText =
        species.lookalikes.isNotEmpty ? species.lookalikes : species.note;
    final photo = species.photo;

    var i = 0;
    Widget step(Widget child) => FadeSlideIn(index: i++, child: child);

    return Scaffold(
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: FoundItButton(species: species),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 340,
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black38,
                child: BackButton(color: Colors.white),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: photo == null
                        ? null
                        : () => openPhotoViewer(context, species),
                    child: SpeciesPhoto(
                        species: species, heroTag: heroTag, radius: 0),
                  ),
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0x66000000)],
                          stops: [0.6, 1],
                        ),
                      ),
                    ),
                  ),
                  if (photo != null)
                    const Positioned(
                      right: 12,
                      bottom: 8,
                      child: IgnorePointer(
                        child: Icon(Icons.fullscreen_rounded,
                            color: Colors.white70, size: 24),
                      ),
                    ),
                  if (photo != null && photo.credit.isNotEmpty)
                    Positioned(
                      left: 16,
                      right: 48,
                      bottom: 10,
                      child: Text(
                        '${photo.credit} · ${photo.licence}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  step(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          species.common,
                          style: serif(text.headlineMedium),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          species.scientific,
                          style: text.titleMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            HazardBadge(species.hazard),
                            Text(species.group, style: text.bodySmall),
                            if (species.beginner)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star_rounded,
                                      size: 16, color: ochreOf(context)),
                                  const SizedBox(width: 3),
                                  Text('Beginner pick', style: text.bodySmall),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (hasWarning && warningText.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    step(_Warning(text: warningText)),
                  ],
                  if (species.hasQuickNotes) ...[
                    if (species.hook.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      step(HookLine(species.hook)),
                    ],
                    const SizedBox(height: 18),
                    step(QuickFacts(species)),
                    if (species.spot.isNotEmpty) ...[
                      const _Rule(),
                      step(SpotInThree(species.spot)),
                    ],
                  ],
                  if (species.hasDetail) ...[
                    const _Rule(),
                    step(_Section(
                      title: 'What to look for',
                      child: Text(species.features,
                          style: text.bodyLarge?.copyWith(height: 1.45)),
                    )),
                    const _Rule(),
                    step(_Section(
                      title: 'When to look',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SeasonBar(species),
                          Text(
                            species.seasonThin
                                ? 'Dark months are the peak. The dot is this month. '
                                    'Few records, so treat this as a rough guide.'
                                : 'Dark months are the peak. The dot is this month.',
                            style: text.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    )),
                    const _Rule(),
                    step(_Section(
                      title: 'Where to look',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Line(icon: Icons.terrain_rounded, text: species.habitat),
                          const SizedBox(height: 8),
                          _Line(icon: Icons.park_rounded, text: species.trees),
                        ],
                      ),
                    )),
                  ] else ...[
                    const _Rule(),
                    step(Text(
                      species.note.isNotEmpty && !hasWarning
                          ? '${species.note}\n\nFull notes for this species are still being written.'
                          : 'Full notes for this species are still being written.',
                      style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                    )),
                    if (species.habitats.isNotEmpty) ...[
                      const _Rule(),
                      step(_Section(
                        title: 'Where to look',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Line(
                              icon: Icons.terrain_rounded,
                              text: species.habitats.join(', '),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Draft. A guide to where it is usually found, not a rule.',
                              style: text.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ],
                  if (pairsFor(species.id).isNotEmpty) ...[
                    const _Rule(),
                    step(OftenConfusedSection(species: species)),
                  ],
                  const _Rule(),
                  step(ReadMoreSection(species)),
                  const _Rule(),
                  if (species.hazard.isEmpty) step(const NoLabelNote()),
                  step(const DisclaimerLine()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Overline(title),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
      ],
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final red = hazardColor('Deadly', Theme.of(context).brightness,
        highContrast: isHighContrast(context));
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: red),
            Expanded(
              child: Container(
                color: red.withAlpha(20),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOOK-ALIKES',
                      style: TextStyle(
                        color: red,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(text, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
