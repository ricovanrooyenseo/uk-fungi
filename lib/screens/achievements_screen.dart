import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../achievements.dart';
import '../theme.dart';
import '../widgets.dart';
import 'life_list_screen.dart';

/// Quiet progress list. Next up first, then what you have done, then the rest.
/// Nothing here can be lost, expires or counts days in a row.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(achievementsProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final unlocked = all.where((a) => a.unlocked).toList();
    final locked = all.where((a) => !a.unlocked).toList();
    final nextUp = [...locked]..sort((a, b) => b.ratio.compareTo(a.ratio));
    final next = nextUp.take(3).toList();
    final rest = locked.where((a) => !next.contains(a)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        Text('Achievements', style: serif(text.headlineSmall)),
        const SizedBox(height: 4),
        Text(
          '${unlocked.length} of ${all.length} done',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        ThinProgress(
            value: all.isEmpty ? 0 : unlocked.length / all.length),
        const SizedBox(height: 16),
        const LifeListStrip(),
        if (next.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Overline('Next up'),
          const SizedBox(height: 8),
          for (final a in next) _AchievementTile(a),
        ],
        if (unlocked.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Overline('Done'),
          const SizedBox(height: 8),
          for (final a in unlocked) _AchievementTile(a),
        ],
        if (rest.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Overline('Later'),
          const SizedBox(height: 8),
          for (final a in rest) _AchievementTile(a),
        ],
        const SizedBox(height: 24),
        Text(
          'Achievements only count what you log. Nothing here rewards picking, '
          'and nothing runs out or resets.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        const DisclaimerLine(),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile(this.a);

  final Achievement a;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final done = a.unlocked;
    final accent = done ? ochreOf(context) : scheme.outline;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withAlpha(done ? 36 : 20),
              shape: BoxShape.circle,
            ),
            child: Icon(a.icon, size: 22, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.title,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  a.description,
                  style: text.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (!done) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: ThinProgress(value: a.ratio)),
                      const SizedBox(width: 10),
                      Text('${a.progress}/${a.target}',
                          style: text.labelSmall),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (done)
            Icon(Icons.check_rounded, color: scheme.primary, size: 22),
        ],
      ),
    );
  }
}
