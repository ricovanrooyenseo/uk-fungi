import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../hollowcap_logo.dart';
import '../motion.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'compare_screen.dart';
import 'credits_screen.dart';
import 'dangerous_screen.dart';
import 'help_screens.dart';
import 'onboarding_screen.dart';
import 'safety_screen.dart';

/// Settings and about: appearance, animations, safety, credits.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final mode = ref.watch(themeModeProvider);
    final motionOn = ref.watch(motionProvider);
    final highContrast = ref.watch(highContrastProvider);
    final comfort = ref.watch(comfortProvider);

    void open(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text('Settings and about',
            style: serif(TextStyle(color: scheme.primary, fontSize: 20))),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: HollowcapLockup(markSize: 44, fontSize: 28),
            ),
          ),
          const Overline('Appearance'),
          const SizedBox(height: 10),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text('Auto'),
                icon: Icon(Icons.brightness_auto_rounded, size: 18),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text('Light'),
                icon: Icon(Icons.light_mode_rounded, size: 18),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text('Dark'),
                icon: Icon(Icons.dark_mode_rounded, size: 18),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (s) =>
                ref.read(themeModeProvider.notifier).set(s.first),
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('High contrast'),
            subtitle: const Text('Stronger text, borders and warning colours'),
            value: highContrast,
            onChanged: (v) => ref.read(highContrastProvider.notifier).set(v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Animations'),
            subtitle: const Text(
                'Soft fades and a little movement. Off automatically if your '
                'phone asks for reduced motion'),
            value: motionOn,
            onChanged: (_) => ref.read(motionProvider.notifier).toggle(),
          ),
          const SizedBox(height: 16),
          const Overline('Field comfort'),
          const SizedBox(height: 10),
          Text('Text size', style: text.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 0, label: Text('Normal')),
              ButtonSegment(value: 1, label: Text('Large')),
              ButtonSegment(value: 2, label: Text('Larger')),
            ],
            selected: {comfort.textSize},
            onSelectionChanged: (s) =>
                ref.read(comfortProvider.notifier).setTextSize(s.first),
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Low glare'),
            subtitle: const Text('Softer, warmer, dimmer colours for dusk'),
            value: comfort.lowGlare,
            onChanged: (v) => ref.read(comfortProvider.notifier).setLowGlare(v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Easy reading'),
            subtitle: const Text('A plainer, more open type style'),
            value: comfort.easyRead,
            onChanged: (v) => ref.read(comfortProvider.notifier).setEasyRead(v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Roomier buttons'),
            subtitle: const Text('Bigger tap targets, easier with cold hands'),
            value: comfort.roomy,
            onChanged: (v) => ref.read(comfortProvider.notifier).setRoomy(v),
          ),
          const SizedBox(height: 16),
          const Overline('Safety'),
          const SizedBox(height: 4),
          _NavTile(
            icon: Icons.health_and_safety_outlined,
            title: 'If something goes wrong',
            subtitle: 'Works offline. Who to call, what to do',
            onTap: () => open(const SafetyScreen()),
          ),
          _NavTile(
            icon: Icons.menu_book_outlined,
            title: 'Mushroom words',
            subtitle: 'Gills, ring, volva and more, in plain English',
            onTap: () => open(const GlossaryScreen()),
          ),
          _NavTile(
            icon: Icons.compare_arrows_rounded,
            title: 'Easily confused',
            subtitle: 'Look-alike pairs side by side',
            onTap: () => open(const ConfusablesScreen()),
          ),
          _NavTile(
            icon: Icons.dangerous_outlined,
            title: 'The dangerous ones',
            subtitle: 'Deadly and poisonous species',
            onTap: () => open(const DangerousScreen()),
          ),
          _NavTile(
            icon: Icons.slideshow_rounded,
            title: 'Show the intro again',
            subtitle: 'Three short pages',
            onTap: () => Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => const OnboardingScreen(replay: true),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Overline('About'),
          const SizedBox(height: 4),
          _NavTile(
            icon: Icons.photo_library_outlined,
            title: 'Credits',
            subtitle: 'Photos and map data',
            onTap: () => open(const CreditsScreen()),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A free passion project. Everything here is a draft and has '
                  'not been reviewed by an expert. Your finds stay on your '
                  'device.',
                  style: text.bodyMedium?.copyWith(height: 1.4),
                ),
                const SizedBox(height: 10),
                const DisclaimerLine(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: scheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right_rounded, color: scheme.outline),
      onTap: onTap,
    );
  }
}
