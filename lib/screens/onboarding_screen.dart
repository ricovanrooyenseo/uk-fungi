import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../hollowcap_logo.dart';
import '../motion.dart';
import '../providers.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'dangerous_screen.dart';

/// Three short pages shown on first launch (and again from About):
/// welcome, the dangerous ones, how it works.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});

  /// True when opened from About: closing then just goes back.
  final bool replay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pages = 3;
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (widget.replay) {
      Navigator.of(context).pop();
    } else {
      ref.read(onboardedProvider.notifier).complete();
    }
  }

  void _next() {
    if (_page >= _pages - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    _controller.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last = _page == _pages - 1;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  child: widget.replay
                      ? Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _finish,
                            child: const Text('Close'),
                          ),
                        )
                      : null,
                ),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: const [
                      _WelcomePage(),
                      _DangerPage(),
                      _HowPage(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: _page > 0
                            ? TextButton(
                                onPressed: _back,
                                child: const Text('Back'),
                              )
                            : null,
                      ),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < _pages; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: i == _page ? 22 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i == _page
                                      ? scheme.primary
                                      : scheme.outlineVariant,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton(
                            onPressed: _next,
                            child: Text(last ? 'Start' : 'Next'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++)
            FadeSlideIn(index: i, child: children[i]),
        ],
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return _PageFrame(
      children: [
        const SizedBox(height: 16),
        const Center(
          child: Sway(child: HollowcapMark(size: 120)),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text('Hollowcap',
              style: serif(text.displaySmall?.copyWith(
                color: scheme.primary,
                height: 1.0,
              ))),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            'UK FUNGI',
            style: text.labelMedium?.copyWith(
              color: ochreOf(context),
              letterSpacing: 3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text('A quiet checklist\nfor UK fungi',
            style: serif(text.displaySmall?.copyWith(
              color: scheme.primary,
              height: 1.1,
            ))),
        const SizedBox(height: 16),
        Text(
          'Tick off what you find, one at a time. See what is in season '
          'and where it tends to grow. No streaks, no pressure.',
          style: text.bodyLarge?.copyWith(height: 1.45),
        ),
        const SizedBox(height: 16),
        Text(
          'Photograph, do not pick.',
          style: serif(text.titleMedium?.copyWith(color: ochreOf(context))),
        ),
      ],
    );
  }
}

class _DangerPage extends ConsumerWidget {
  const _DangerPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final deadly = ref.watch(speciesProvider).maybeWhen(
          data: (all) => dangerousSpecies(all, deadlyOnly: true),
          orElse: () => dangerousSpecies(const [], deadlyOnly: true),
        );
    return _PageFrame(
      children: [
        const Overline('Before you start'),
        const SizedBox(height: 6),
        Text('Know the dangerous ones',
            style: serif(text.headlineMedium?.copyWith(color: scheme.primary))),
        const SizedBox(height: 12),
        Text(
          'A few UK fungi can kill, and several look like ordinary '
          'mushrooms. They are marked in the app with a red label. Tap one '
          'to see what it looks like.',
          style: text.bodyLarge?.copyWith(height: 1.45),
        ),
        const SizedBox(height: 16),
        if (deadly.isNotEmpty) DangerStrip(species: deadly),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Text(
            'This app cannot confirm what you found or whether it is safe to '
            'eat. It has no “edible” badge on purpose. Never eat a wild '
            'mushroom because an app said so.',
            style: text.bodyMedium?.copyWith(height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _HowPage extends StatelessWidget {
  const _HowPage();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    Widget row(IconData icon, String title, String body) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: text.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(body, style: text.bodyMedium?.copyWith(height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        );
    return _PageFrame(
      children: [
        const Overline('How it works'),
        const SizedBox(height: 6),
        Text('Find, tick, repeat',
            style: serif(text.headlineMedium?.copyWith(color: scheme.primary))),
        const SizedBox(height: 20),
        row(Icons.grid_view_rounded, 'Checklist',
            'Your life list. Tick a species when you have photographed it.'),
        row(Icons.map_rounded, 'Map',
            'Drop a pin where you found something, and see likely habitats. '
            'Works offline.'),
        row(Icons.wb_sunny_rounded, 'Today',
            'What is usually in season this month, nudged by the habitat '
            'you pick.'),
        row(Icons.emoji_events_rounded, 'Awards',
            'Quiet milestones that come from your finds. Nothing to keep up.'),
        const SizedBox(height: 4),
        Text(
          'All the information here is a draft and has not been checked by '
          'an expert yet.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
