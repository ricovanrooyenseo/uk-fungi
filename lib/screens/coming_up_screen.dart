import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models.dart';
import '../motion.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'identify_screen.dart' show SpeciesRow;

/// A look ahead: what starts to appear, and what is at its best, in any month.
/// It opens on next month. Seasons are drafts built from past UK records.
class ComingUpScreen extends ConsumerStatefulWidget {
  const ComingUpScreen({super.key});

  @override
  ConsumerState<ComingUpScreen> createState() => _ComingUpScreenState();
}

class _ComingUpScreenState extends ConsumerState<ComingUpScreen> {
  late int _month = DateTime.now().month % 12 + 1; // next month, 1 to 12
  final Set<String> _expanded = {};

  static const _show = 8;

  int _prev(int m) => m == 1 ? 12 : m - 1;
  int _next(int m) => m == 12 ? 1 : m + 1;

  int _rank(String hazard) => switch (hazard) {
        'Deadly' => 0,
        'Poisonous' => 1,
        'Caution' => 2,
        'Controlled substance' => 3,
        _ => 4,
      };

  /// Deadly and poisonous first, so they are known before they are seen.
  List<Species> _sorted(Iterable<Species> list) => list.toList()
    ..sort((a, b) {
      final h = _rank(a.hazard).compareTo(_rank(b.hazard));
      return h != 0 ? h : a.common.compareTo(b.common);
    });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(speciesProvider);
    final thisMonth = DateTime.now().month;
    final label = _month == thisMonth
        ? 'This month'
        : _month == _next(thisMonth)
            ? 'Next month'
            : '';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text('Coming up',
            style: serif(TextStyle(color: scheme.primary, fontSize: 20))),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load the species list.\n$e')),
        data: (all) {
          final dated = all.where((s) => s.months.isNotEmpty).toList();
          // Starting: in season this month but not the month before.
          final starting = _sorted(dated.where((s) =>
              s.months.contains(_month) && !s.months.contains(_prev(_month))));
          // At their best: peak this month, and not already listed as starting.
          final best = _sorted(dated.where((s) =>
              s.peak.contains(_month) &&
              !(s.months.contains(_month) &&
                  !s.months.contains(_prev(_month)))));

          Widget section(String key, String title, String blurb,
              List<Species> list) {
            if (list.isEmpty) return const SizedBox.shrink();
            final open = _expanded.contains(key);
            final shown = open ? list : list.take(_show).toList();
            return Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Overline('$title (${list.length})'),
                  const SizedBox(height: 4),
                  Text(blurb,
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 10),
                  for (final s in shown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SpeciesRow(
                        species: s,
                        month: _month,
                        tagPrefix: 'coming-$key',
                        peakLabel: 'Peak in ${monthFull[_month - 1]}',
                      ),
                    ),
                  if (!open && list.length > _show)
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() => _expanded.add(key)),
                        child: Text('Show all ${list.length}'),
                      ),
                    ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              FadeSlideIn(
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Earlier month',
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () => setState(() {
                        _month = _prev(_month);
                        _expanded.clear();
                      }),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          if (label.isNotEmpty)
                            Text(label,
                                style: text.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant)),
                          Text(monthFull[_month - 1],
                              style: serif(text.headlineMedium)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Later month',
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: () => setState(() {
                        _month = _next(_month);
                        _expanded.clear();
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Deadly and poisonous species are listed first, so you know '
                'them before you meet them. Seasons are drafts built from '
                'past UK records, and weather can shift them by weeks.',
                style: text.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
              ),
              if (starting.isEmpty && best.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: Text(
                    'A quiet month. Nothing new starts, and nothing peaks. '
                    'Try the month before or after.',
                    style: text.bodyLarge,
                  ),
                ),
              section('start', 'Starting to appear',
                  'Not out the month before, but in season in '
                      '${monthFull[_month - 1]}.',
                  starting),
              section('best', 'At their best',
                  'Their busiest time in ${monthFull[_month - 1]}.', best),
              const SizedBox(height: 22),
              const DisclaimerLine(),
            ],
          );
        },
      ),
    );
  }
}
