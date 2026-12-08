import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User switch for animations. Also off when the phone asks for reduced motion.
class MotionNotifier extends Notifier<bool> {
  static const _key = 'motion_on_v1';

  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool(_key);
    if (saved != null) state = saved;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, state);
  }
}

final motionProvider =
    NotifierProvider<MotionNotifier, bool>(MotionNotifier.new);

bool animationsOn(BuildContext context, WidgetRef ref) {
  return ref.watch(motionProvider) && !MediaQuery.disableAnimationsOf(context);
}

/// Fades and slides its child up, a touch later for each [index].
class FadeSlideIn extends ConsumerStatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  ConsumerState<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends ConsumerState<FadeSlideIn> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: 45 * math.min(widget.index, 10));
    Future<void>.delayed(delay, () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!animationsOn(context, ref)) return widget.child;
    return AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : const Offset(0, 0.04),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// A slow, gentle sway from the base, to catch the eye without nagging.
class Sway extends ConsumerStatefulWidget {
  const Sway({super.key, required this.child, this.amount = 0.05});

  final Widget child;
  final double amount;

  @override
  ConsumerState<Sway> createState() => _SwayState();
}

class _SwayState extends ConsumerState<Sway>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!animationsOn(context, ref)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value) * 2 - 1;
        return Transform.rotate(
          angle: t * widget.amount,
          alignment: Alignment.bottomCenter,
          child: child,
        );
      },
    );
  }
}
