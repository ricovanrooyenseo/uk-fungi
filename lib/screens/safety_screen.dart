import 'package:flutter/material.dart';

import '../motion.dart';
import '../read_more.dart';
import '../theme.dart';
import '../widgets.dart';

/// "If something goes wrong": a calm, offline page to read in a hurry.
///
/// Draft wording from general knowledge, still to be checked by a clinician.
/// It works with no signal; the call buttons only need a phone.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final red = hazardColor('Deadly', Theme.of(context).brightness,
        highContrast: isHighContrast(context));

    var i = 0;
    Widget step(Widget child) => FadeSlideIn(index: i++, child: child);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text('If something goes wrong',
            style: serif(TextStyle(color: scheme.primary, fontSize: 20))),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          step(
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: red.withAlpha(22),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: red.withAlpha(120)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Think someone has eaten a wild mushroom?',
                      style: serif(text.titleLarge)),
                  const SizedBox(height: 8),
                  Text(
                    'Act now. Do not wait for symptoms. With some poisonous '
                    'mushrooms, people feel fine for hours or even days before '
                    'they become seriously ill.',
                    style: text.bodyLarge?.copyWith(height: 1.45),
                  ),
                  const SizedBox(height: 14),
                  _CallButton(
                    label: 'Call 999',
                    detail: 'Collapse, fits, trouble breathing, '
                        'or cannot be woken',
                    number: '999',
                    color: red,
                    strong: true,
                  ),
                  const SizedBox(height: 8),
                  const _CallButton(
                    label: 'Call NHS 111',
                    detail: 'For advice when the person seems well',
                    number: '111',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          step(const _Block(
            title: 'While you wait',
            icon: Icons.checklist_rounded,
            lines: [
              'Stay with the person and keep them calm.',
              'Do not make them sick, and do not give them anything to drink '
                  'or eat unless a medical adviser says to.',
              'Write down roughly what was eaten, how much, and when.',
              'Keep any leftover mushroom, and take a photo of it. A piece '
                  'in a paper bag or a clean container helps doctors. Wash '
                  'your hands afterwards.',
              'Take the photos and the leftovers with you to hospital.',
            ],
          )),
          const SizedBox(height: 16),
          step(const _Block(
            title: 'Children and dogs',
            icon: Icons.pets_rounded,
            lines: [
              'If a child has put a wild mushroom in their mouth, take it '
                  'out, check their mouth, and call NHS 111 or 999.',
              'If a dog has eaten one, call a vet straight away. Take a '
                  'photo or a piece of the mushroom with you.',
            ],
          )),
          const SizedBox(height: 16),
          step(const _Block(
            title: 'Out on a walk',
            icon: Icons.forest_rounded,
            lines: [
              'Photograph, do not pick. A clear photo of the cap, the '
                  'gills or pores underneath, and the base of the stem is '
                  'worth more than a handful.',
              'Never taste, and never rely on an app to say a mushroom is '
                  'safe. This one does not try to.',
              'Mushrooms can look different when young, old, wet or dry.',
              'Wash your hands after touching fungi, before you eat.',
            ],
          )),
          const SizedBox(height: 16),
          step(const _Block(
            title: 'Looking after the woods',
            icon: Icons.eco_rounded,
            lines: [
              'Stay on paths where you can, and keep your steps light. '
                  'Fungi grow in the soil you are walking on.',
              'Ask before going on private land. Many nature reserves and '
                  'protected sites do not allow picking, and some species '
                  'are protected by law.',
              'Leave rare, old and very young ones alone, so they can '
                  'spread their spores.',
              'Leave things as you found them, including logs and leaf '
                  'litter.',
            ],
          )),
          const SizedBox(height: 22),
          step(Text(
            'This page works without signal. It is a draft, written from '
            'general knowledge, and has not been checked by a doctor or '
            'other expert yet. In an emergency, follow the advice of the '
            'emergency services.',
            style: text.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          )),
          const SizedBox(height: 12),
          step(const DisclaimerLine()),
        ],
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({
    required this.label,
    required this.detail,
    required this.number,
    this.color,
    this.strong = false,
  });

  final String label;
  final String detail;
  final String number;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.primary;
    final fg = strong ? Colors.white : c;
    return Material(
      color: strong ? c : scheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => openLink(context, Uri(scheme: 'tel', path: number)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: strong ? null : Border.all(color: c.withAlpha(140)),
          ),
          child: Row(
            children: [
              Icon(Icons.call_rounded, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: TextStyle(
                            color: fg,
                            fontWeight: FontWeight.w800,
                            fontSize: 17)),
                    Text(detail,
                        style: TextStyle(
                            color: strong ? Colors.white : scheme.onSurface,
                            fontSize: 13,
                            height: 1.3)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.icon, required this.lines});

  final String title;
  final IconData icon;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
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
          Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: text.titleMedium)),
            ],
          ),
          const SizedBox(height: 10),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 10),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(l, style: text.bodyMedium?.copyWith(height: 1.4)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
