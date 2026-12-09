import 'package:flutter/material.dart';

import 'theme.dart';

/// The Fieldcap mark: a furrow-capped mushroom standing on a ground line.
///
/// Every shape is a cubic Bezier on an 80 x 80 grid, matching the design
/// drawing, so it scales cleanly from the app bar up to the welcome page.
/// The cap and the gill band share the same outline width so their outer
/// edges line up exactly.
class FieldcapMark extends StatelessWidget {
  const FieldcapMark({super.key, this.size = 40, this.inverted = false});

  final double size;

  /// Cream mark for use on a green background (app icon style).
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final green = scheme.primary;
    final paper = scheme.surface;
    return Semantics(
      label: 'Fieldcap logo',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _MarkPainter(
            cap: inverted ? const Color(0xFFF6F3EC) : green,
            furrow: inverted ? const Color(0xFF2F4A3A) : paper,
            outline: inverted ? const Color(0xFFF6F3EC) : green,
            ground: inverted ? const Color(0xFFD4A257) : ochreOf(context),
            // Thicker outlines when small so the mark stays crisp.
            strokeBoost: size < 48 ? 1.6 : 1.0,
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({
    required this.cap,
    required this.furrow,
    required this.outline,
    required this.ground,
    required this.strokeBoost,
  });

  final Color cap;
  final Color furrow;
  final Color outline;
  final Color ground;
  final double strokeBoost;

  static const _stemFill = Color(0xFFE8E0CC);
  static const _bandFill = Color(0xFFD9C79A);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 80.0;
    canvas.save();
    canvas.scale(s);

    Paint fill(Color c) => Paint()
      ..style = PaintingStyle.fill
      ..color = c
      ..isAntiAlias = true;
    Paint line(Color c, double w, {bool round = false}) => Paint()
      ..style = PaintingStyle.stroke
      ..color = c
      ..strokeWidth = w * strokeBoost
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
      ..isAntiAlias = true;

    // Stem (drawn first; the band and cap sit over its top).
    final stem = Path()
      ..moveTo(34, 49)
      ..cubicTo(35, 58, 33, 64, 29, 69)
      ..cubicTo(27, 72, 29, 74, 34, 74)
      ..lineTo(46, 74)
      ..cubicTo(51, 74, 53, 72, 51, 69)
      ..cubicTo(47, 64, 45, 58, 46, 49)
      ..close();
    canvas.drawPath(stem, fill(_stemFill));
    canvas.drawPath(stem, line(outline, 1.5));

    // Gill band: as wide as the cap, outer edge on the cap's edge.
    final band = Path()
      ..moveTo(9, 43)
      ..cubicTo(9, 45, 10, 46, 12, 46.5)
      ..cubicTo(24, 49, 56, 49, 68, 46.5)
      ..cubicTo(70, 46, 71, 45, 71, 43)
      ..cubicTo(71, 49, 62, 52.5, 40, 52.5)
      ..cubicTo(18, 52.5, 9, 49, 9, 43)
      ..close();
    canvas.drawPath(band, fill(_bandFill));
    canvas.drawPath(band, line(outline, 1.2));

    // Cap, filled and outlined in the same colour as the band's outline.
    final capPath = Path()
      ..moveTo(9, 43)
      ..cubicTo(7, 22, 22, 10, 40, 10)
      ..cubicTo(58, 10, 73, 22, 71, 43)
      ..cubicTo(71, 45, 70, 46, 68, 46.5)
      ..cubicTo(56, 49, 24, 49, 12, 46.5)
      ..cubicTo(10, 46, 9, 45, 9, 43)
      ..close();
    canvas.drawPath(capPath, fill(cap));
    canvas.drawPath(capPath, line(cap, 1.2));

    // Three furrow arcs.
    final arcPaint = line(furrow, 1.8, round: true);
    canvas.drawPath(
      Path()
        ..moveTo(15, 42)
        ..cubicTo(15, 27, 25, 17, 40, 17)
        ..cubicTo(55, 17, 65, 27, 65, 42),
      arcPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(24, 42)
        ..cubicTo(24, 32, 31, 25, 40, 25)
        ..cubicTo(49, 25, 56, 32, 56, 42),
      arcPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(32, 42)
        ..cubicTo(32, 37, 35, 33, 40, 33)
        ..cubicTo(45, 33, 48, 37, 48, 42),
      arcPaint,
    );

    // Ground line.
    canvas.drawLine(const Offset(10, 75.5), const Offset(70, 75.5),
        line(ground, 2, round: true));

    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.cap != cap ||
      old.furrow != furrow ||
      old.outline != outline ||
      old.ground != ground ||
      old.strokeBoost != strokeBoost;
}

/// Mark plus the word "Fieldcap", with a small "UK FUNGI" line beneath.
class FieldcapLockup extends StatelessWidget {
  const FieldcapLockup({
    super.key,
    this.markSize = 34,
    this.fontSize = 22,
    this.showSubtitle = true,
  });

  final double markSize;
  final double fontSize;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldcapMark(size: markSize),
        SizedBox(width: markSize * 0.22),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fieldcap',
              style: serif(TextStyle(
                color: scheme.primary,
                fontSize: fontSize,
                height: 1.0,
              )),
            ),
            if (showSubtitle)
              Padding(
                padding: const EdgeInsets.only(top: 3, left: 1),
                child: Text(
                  'UK FUNGI',
                  style: TextStyle(
                    color: ochreOf(context),
                    fontSize: (fontSize * 0.4).clamp(8.0, 13.0),
                    letterSpacing: fontSize * 0.11,
                    fontWeight: FontWeight.w600,
                    height: 1.0,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
