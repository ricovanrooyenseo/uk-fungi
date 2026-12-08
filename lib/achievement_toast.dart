import 'dart:async';

import 'package:flutter/material.dart';

import 'achievements.dart';
import 'theme.dart';

/// A small card that slides in from the top, pulses once, and leaves by itself.
/// It never blocks the screen and ignores taps, so logging can carry on.
void showAchievementToast(OverlayState overlay, Achievement a) {
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _AchievementToast(a, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _AchievementToast extends StatefulWidget {
  const _AchievementToast(this.a, {required this.onDone});

  final Achievement a;
  final VoidCallback onDone;

  @override
  State<_AchievementToast> createState() => _AchievementToastState();
}

class _AchievementToastState extends State<_AchievementToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final top = MediaQuery.of(context).padding.top + 12;

    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final inT = Curves.easeOutCubic.transform((t / 0.12).clamp(0.0, 1.0));
            final outT = Curves.easeInCubic
                .transform(((t - 0.88) / 0.12).clamp(0.0, 1.0));
            final visible = inT * (1 - outT);
            final pulse = ((t - 0.08) / 0.3).clamp(0.0, 1.0);
            return Opacity(
              opacity: visible,
              child: Transform.translate(
                offset: Offset(0, (1 - visible) * -24),
                child: Material(
                  color: scheme.surface,
                  elevation: 3,
                  shadowColor: Colors.black26,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.scale(
                                scale: 0.8 + pulse * 0.9,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: ochreOf(context)
                                          .withAlpha(((1 - pulse) * 140).round()),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: ochreOf(context).withAlpha(36),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(widget.a.icon,
                                    size: 22, color: ochreOf(context)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Achievement',
                                  style: text.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant)),
                              Text(widget.a.title,
                                  style: text.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
