import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../art.dart';
import '../habitats.dart';
import '../models.dart';
import '../motion.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';

/// Memory: every find, newest first. Swipe to remove, with Undo.
class FindsScreen extends ConsumerWidget {
  const FindsScreen({super.key, required this.species});

  final List<Species> species;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finds = ref.watch(findsProvider).value ?? const <Find>[];
    final byId = {for (final s in species) s.id: s};
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    if (finds.isEmpty) {
      final demo = byId['amanita-muscaria'] ?? species.first;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(opacity: 0.6, child: MushroomArt(demo, size: 120)),
              const SizedBox(height: 16),
              Text('Nothing here yet', style: serif(text.titleLarge)),
              const SizedBox(height: 6),
              Text(
                'When you find something, it will be waiting here.',
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: finds.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: scheme.outlineVariant),
      itemBuilder: (context, i) {
        final find = finds[i];
        final s = byId[find.speciesId];
        final d = find.when;
        final when = '${d.day} ${monthNames[d.month - 1]} ${d.year}';
        return FadeSlideIn(
          index: i % 8,
          child: Dismissible(
            key: ValueKey(find.id),
            background: Container(color: scheme.surfaceContainerHighest),
            onDismissed: (_) {
              final notifier = ref.read(findsProvider.notifier);
              notifier.remove(find.id);
              final messenger = ScaffoldMessenger.of(context);
              messenger.hideCurrentSnackBar();
              messenger.showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
      persist: false,
      duration: const Duration(seconds: 4),
                  content: const Text('Removed'),
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => notifier.restore(find),
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  if (s != null)
                    SizedBox(width: 56, height: 56, child: SpeciesImage(s, radius: 10)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s?.common ?? find.speciesId,
                          style: serif(text.titleMedium),
                        ),
                        Text(
                          when,
                          style: text.bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () async {
                            final pick = await pickHabitat(
                                context, find.habitat,
                                title: 'Where was this?');
                            if (pick != null) {
                              ref
                                  .read(findsProvider.notifier)
                                  .setHabitat(find.id, pick);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  habitatIcon(find.habitat),
                                  size: 15,
                                  color: find.habitat.isEmpty
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  find.habitat.isEmpty
                                      ? 'Add habitat'
                                      : find.habitat,
                                  style: text.bodySmall?.copyWith(
                                    color: find.habitat.isEmpty
                                        ? scheme.primary
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (s != null) HazardBadge(s.hazard),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
