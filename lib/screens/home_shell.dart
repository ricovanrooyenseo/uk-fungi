import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../hollowcap_logo.dart';
import '../motion.dart';
import '../providers.dart';
import '../theme.dart';
import 'about_screen.dart';
import 'safety_screen.dart';
import 'achievements_screen.dart';
import 'checklist_screen.dart';
import 'finds_screen.dart';
import 'map_screen.dart';
import 'today_screen.dart';

/// Five tabs, same layout everywhere: Today, Checklist, My finds, Map, Achievements.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final speciesAsync = ref.watch(speciesProvider);
    final motionOn = ref.watch(motionProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: HollowcapLockup(),
        ),
        actions: [
          IconButton(
            tooltip: motionOn ? 'Turn animations off' : 'Turn animations on',
            icon: Icon(
              motionOn ? Icons.auto_awesome_rounded : Icons.auto_awesome_outlined,
              color: motionOn ? ochreOf(context) : scheme.outline,
            ),
            onPressed: () => ref.read(motionProvider.notifier).toggle(),
          ),
          IconButton(
            tooltip: 'If something goes wrong',
            icon: Icon(Icons.health_and_safety_outlined,
                color: scheme.onSurfaceVariant),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SafetyScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings and about',
            icon: Icon(Icons.settings_outlined, color: scheme.onSurfaceVariant),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: speciesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load the species list.\n$e')),
        data: (species) => IndexedStack(
          index: _index,
          children: [
            TodayScreen(species: species),
            ChecklistScreen(species: species),
            FindsScreen(species: species),
            MapScreen(species: species),
            const AchievementsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: scheme.surfaceContainerLow,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Checklist',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'My finds',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events_rounded),
            label: 'Awards',
            tooltip: 'Achievements',
          ),
        ],
      ),
    );
  }
}
