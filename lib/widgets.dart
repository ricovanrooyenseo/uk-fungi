import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'achievement_toast.dart';
import 'achievements.dart';
import 'art.dart';
import 'habitats.dart';
import 'models.dart';
import 'motion.dart';
import 'providers.dart';
import 'theme.dart';

const monthLetters = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
const monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const monthFull = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Small uppercase label used for section titles.
class Overline extends StatelessWidget {
  const Overline(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}

/// Hazard label only. There is deliberately no "edible" or "safe" badge.
class HazardBadge extends StatelessWidget {
  const HazardBadge(this.hazard, {super.key});

  final String hazard;

  @override
  Widget build(BuildContext context) {
    if (hazard.isEmpty) return const SizedBox.shrink();
    final color = hazardColor(hazard, Theme.of(context).brightness,
        highContrast: isHighContrast(context));
    final icon = switch (hazard) {
      'Deadly' => Icons.dangerous_rounded,
      'Poisonous' => Icons.warning_amber_rounded,
      'Caution' => Icons.error_outline_rounded,
      _ => Icons.block_rounded,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(Theme.of(context).brightness == Brightness.dark ? 40 : 28),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            hazard,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// The picture for a species: its photo when there is one, otherwise a quiet
/// illustration on a soft tint. Fills whatever space it is given.
class SpeciesImage extends StatelessWidget {
  const SpeciesImage(this.species, {super.key, this.radius = 14});

  final Species species;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photo = species.photo;
    final placeholder = _Placeholder(species);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: photo == null
          ? placeholder
          : Image.asset(
              photo.file,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.species);

  final Species species;

  @override
  Widget build(BuildContext context) {
    final tint = artStyleFor(species).color;
    return LayoutBuilder(
      builder: (context, box) {
        final side = box.biggest.shortestSide.isFinite ? box.biggest.shortestSide : 120.0;
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: tint.withAlpha(46),
          alignment: Alignment.center,
          child: MushroomArt(species, size: side * 0.62),
        );
      },
    );
  }
}

/// [SpeciesImage] wrapped in a [Hero] so it grows smoothly into the detail page.
class SpeciesPhoto extends StatelessWidget {
  const SpeciesPhoto({
    super.key,
    required this.species,
    required this.heroTag,
    this.radius = 14,
  });

  final Species species;
  final String heroTag;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Hero(tag: heroTag, child: SpeciesImage(species, radius: radius));
  }
}

/// Twelve boxes, one per month. Filled = usually seen, strong = peak.
/// A small dot marks the current month.
class SeasonBar extends ConsumerWidget {
  const SeasonBar(this.species, {super.key});

  final Species species;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final animate = animationsOn(context, ref);
    final nowMonth = DateTime.now().month;

    return Row(
      children: List.generate(12, (i) {
        final m = i + 1;
        final seen = species.months.contains(m);
        final peak = species.peak.contains(m);
        final fill = peak
            ? scheme.primary
            : seen
                ? scheme.primary.withAlpha(90)
                : scheme.surfaceContainerHighest;
        final textColor = peak
            ? scheme.onPrimary
            : seen
                ? scheme.onSurface
                : scheme.onSurfaceVariant.withAlpha(150);

        Widget cell = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                monthLetters[i],
                style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            const SizedBox(height: 5),
            m == nowMonth
                ? Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: ochreOf(context),
                      shape: BoxShape.circle,
                    ),
                  )
                : const SizedBox(height: 5),
          ],
        );

        if (animate) {
          cell = TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Duration(milliseconds: 260 + i * 40),
            curve: Curves.easeOutCubic,
            builder: (context, v, child) => Opacity(opacity: v, child: child),
            child: cell,
          );
        }
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: cell,
          ),
        );
      }),
    );
  }
}

/// A thin bar that only ever fills.
class ThinProgress extends StatelessWidget {
  const ThinProgress({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0).toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: LinearProgressIndicator(
          value: math.max(v, value > 0 ? 0.01 : 0),
          minHeight: 6,
          backgroundColor: scheme.surfaceContainerHighest,
          color: scheme.primary,
        ),
      ),
    );
  }
}

/// Logs a find in one tap and offers Undo. Nothing here can fail loudly.
Future<void> logFind(BuildContext context, WidgetRef ref, Species s) async {
  HapticFeedback.lightImpact();
  final messenger = ScaffoldMessenger.of(context);
  final overlay = Overlay.of(context);
  final motionOn = ref.read(motionProvider);
  final notifier = ref.read(findsProvider.notifier);
  final allSpecies = ref.read(speciesProvider).value ?? const <Species>[];
  final before = computeAchievements(
          allSpecies, ref.read(findsProvider).value ?? const <Find>[])
      .where((a) => a.unlocked)
      .map((a) => a.id)
      .toSet();
  final habitat = ref.read(habitatNowProvider);
  final find = await notifier.add(s.id, habitat: habitat);
  final newly = computeAchievements(
          allSpecies, ref.read(findsProvider).value ?? const <Find>[])
      .where((a) => a.unlocked && !before.contains(a.id))
      .toList();
  final showToast = newly.isNotEmpty && motionOn;
  if (showToast) showAchievementToast(overlay, newly.first);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      persist: false,
      duration: const Duration(seconds: 4),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(habitat.isEmpty
              ? 'Logged ${s.common}'
              : 'Logged ${s.common} · $habitat'),
          if (newly.isNotEmpty && !showToast)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                'Achievement: ${newly.first.title}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => notifier.remove(find.id),
      ),
    ),
  );
}

/// One short line, shown wherever a find is logged or a species is read.
class DisclaimerLine extends StatelessWidget {
  const DisclaimerLine({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      'This app cannot confirm what you found or whether it is safe to eat. '
      'Photograph, do not pick.',
      style: Theme.of(context)
          .textTheme
          .bodySmall
          ?.copyWith(color: scheme.onSurfaceVariant),
    );
  }
}

/// Said wherever a species has no hazard label, and under the helper results.
/// There is deliberately no "safe" badge, so a missing label must not read as one.
class NoLabelNote extends StatelessWidget {
  const NoLabelNote({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      'No hazard label does not mean safe. It only means nothing has been '
      'flagged in this draft.',
      style: Theme.of(context)
          .textTheme
          .bodySmall
          ?.copyWith(color: scheme.onSurfaceVariant),
    );
  }
}
