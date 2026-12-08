import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'motion.dart';
import 'providers.dart';
import 'widgets.dart';

/// The one big button. A quiet press: a tiny squeeze and the icon becomes a tick.
class FoundItButton extends ConsumerStatefulWidget {
  const FoundItButton({super.key, required this.species, this.height = 52});

  final Species species;
  final double height;

  @override
  ConsumerState<FoundItButton> createState() => _FoundItButtonState();
}

class _FoundItButtonState extends ConsumerState<FoundItButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0.97), weight: 40),
    TweenSequenceItem(tween: Tween<double>(begin: 0.97, end: 1), weight: 60),
  ]).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap() {
    // ref.watch is only allowed in build, so read the setting directly here.
    final motionOn =
        ref.read(motionProvider) && !MediaQuery.disableAnimationsOf(context);
    if (motionOn) _c.forward(from: 0);
    logFind(context, ref, widget.species);
  }

  @override
  Widget build(BuildContext context) {
    final found = ref.watch(foundIdsProvider).contains(widget.species.id);

    return ScaleTransition(
      scale: _scale,
      child: SizedBox(
        width: double.infinity,
        height: widget.height,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          onPressed: _tap,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Icon(
              found ? Icons.check_rounded : Icons.add_rounded,
              key: ValueKey(found),
            ),
          ),
          label: Text(found ? 'Found again' : 'Found it'),
        ),
      ),
    );
  }
}
