import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'models.dart';

/// Original, hand-drawn style illustrations, so the app has pictures before
/// any licensed photos are sourced. Real photos can replace these later.

class ArtStyle {
  const ArtStyle(this.color, {this.spots = false});
  final Color color;
  final bool spots;
}

const _known = <String, ArtStyle>{
  'amanita-muscaria': ArtStyle(Color(0xFFD6382B), spots: true),
  'trametes-versicolor': ArtStyle(Color(0xFF7E8B93)),
  'auricularia-auricula-judae': ArtStyle(Color(0xFF8B4B3B)),
  'fomitopsis-betulina': ArtStyle(Color(0xFFC9B79C)),
  'laetiporus-sulphureus': ArtStyle(Color(0xFFF2A516)),
  'lycoperdon-perlatum': ArtStyle(Color(0xFFE9DFCB)),
  'phallus-impudicus': ArtStyle(Color(0xFFEFE8D8)),
  'coprinus-comatus': ArtStyle(Color(0xFFEAE4D8)),
  'amanita-phalloides': ArtStyle(Color(0xFF9AA24F)),
  'agaricus-campestris': ArtStyle(Color(0xFFEDE6D8)),
  'cantharellus-cibarius': ArtStyle(Color(0xFFEAA624)),
  'hygrophoropsis-aurantiaca': ArtStyle(Color(0xFFE07B26)),
  'galerina-marginata': ArtStyle(Color(0xFFB87B3A)),
  'kuehneromyces-mutabilis': ArtStyle(Color(0xFFC49A55)),
  'marasmius-oreades': ArtStyle(Color(0xFFD9B98A)),
  'clitocybe-rivulosa': ArtStyle(Color(0xFFD3CFC6)),
  'amanita-pantherina': ArtStyle(Color(0xFF7A5838), spots: true),
  'amanita-rubescens': ArtStyle(Color(0xFFC59A87), spots: true),
  'psilocybe-semilanceata': ArtStyle(Color(0xFFB59A4A)),
  'gliophorus-psittacinus': ArtStyle(Color(0xFF6FBF4F)),
};

const _groupBase = <String, Color>{
  'Cap and stem': Color(0xFFB98A5E),
  'Brackets and crusts': Color(0xFF8C7B6B),
  'Puffballs, stinkhorns and earthstars': Color(0xFFE2D6BC),
  'Jelly fungi': Color(0xFFA05A3C),
  'Clubs, corals and tooth fungi': Color(0xFFE6B25A),
  'Cup fungi and morels': Color(0xFFE9842C),
  'Other (crusts, spot and cinder fungi)': Color(0xFF7A6A5B),
};

ArtStyle artStyleFor(Species s) {
  final known = _known[s.id];
  if (known != null) return known;
  final base = _groupBase[s.group] ?? const Color(0xFFA08968);
  var h = 7;
  for (final c in s.id.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  final hsl = HSLColor.fromColor(base);
  final shift = ((h % 40) - 20).toDouble();
  final light = (hsl.lightness + (((h ~/ 40) % 20) - 10) / 100)
      .clamp(0.2, 0.85)
      .toDouble();
  final color = hsl
      .withHue((hsl.hue + shift + 360) % 360)
      .withLightness(light)
      .toColor();
  return ArtStyle(color, spots: s.scientific.startsWith('Amanita'));
}

enum ArtKind { capStem, bracket, puffball, jelly, club, cup, crust }

ArtKind artKindFor(String group) {
  if (group.startsWith('Brackets')) return ArtKind.bracket;
  if (group.startsWith('Puffballs')) return ArtKind.puffball;
  if (group.startsWith('Jelly')) return ArtKind.jelly;
  if (group.startsWith('Clubs')) return ArtKind.club;
  if (group.startsWith('Cup')) return ArtKind.cup;
  if (group.startsWith('Other')) return ArtKind.crust;
  return ArtKind.capStem;
}

Color _shade(Color c, double amount) {
  final hsl = HSLColor.fromColor(c);
  return hsl
      .withLightness((hsl.lightness + amount).clamp(0.0, 1.0).toDouble())
      .toColor();
}

Color _muted(Color c) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withSaturation((hsl.saturation * 0.5).clamp(0.0, 1.0).toDouble()).toColor();
}

class MushroomArt extends StatelessWidget {
  const MushroomArt(this.species, {super.key, this.size = 96});

  final Species species;
  final double size;

  @override
  Widget build(BuildContext context) {
    final full = artStyleFor(species);
    // Placeholder pictures are deliberately quiet, so they read as "no photo
    // yet" and not as the main look of the app.
    final style = ArtStyle(_muted(full.color), spots: full.spots);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ArtPainter(artKindFor(species.group), style),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.kind, this.style);

  final ArtKind kind;
  final ArtStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final color = style.color;

    // Soft ground shadow under everything.
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * .5, h * .9), width: w * .64, height: h * .08),
      Paint()..color = const Color(0x24000000),
    );

    switch (kind) {
      case ArtKind.capStem:
        _capStem(canvas, w, h, color);
      case ArtKind.bracket:
        _bracket(canvas, w, h, color);
      case ArtKind.puffball:
        _puffball(canvas, w, h, color);
      case ArtKind.jelly:
        _jelly(canvas, w, h, color);
      case ArtKind.club:
        _club(canvas, w, h, color);
      case ArtKind.cup:
        _cup(canvas, w, h, color);
      case ArtKind.crust:
        _crust(canvas, w, h, color);
    }
  }

  void _capStem(Canvas canvas, double w, double h, Color color) {
    final stem = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * .40, h * .46, w * .60, h * .90),
      Radius.circular(w * .08),
    );
    canvas.drawRRect(stem, Paint()..color = const Color(0xFFF3EBDD));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * .53, h * .46, w * .60, h * .90),
        Radius.circular(w * .04),
      ),
      Paint()..color = const Color(0x16000000),
    );

    // Underside of the cap, peeking out below.
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * .5, h * .56), width: w * .76, height: h * .09),
      Paint()..color = _shade(color, -0.22),
    );

    final cap = Path()
      ..moveTo(w * .12, h * .55)
      ..cubicTo(w * .12, h * .12, w * .88, h * .12, w * .88, h * .55)
      ..quadraticBezierTo(w * .5, h * .60, w * .12, h * .55)
      ..close();
    final capRect = Rect.fromLTWH(w * .1, h * .15, w * .8, h * .45);
    canvas.drawPath(
      cap,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_shade(color, 0.08), _shade(color, -0.08)],
        ).createShader(capRect),
    );
    canvas.drawOval(
      Rect.fromLTWH(w * .22, h * .22, w * .2, h * .08),
      Paint()..color = const Color(0x50FFFFFF),
    );

    if (style.spots) {
      final spot = Paint()..color = const Color(0xE6FFFFFF);
      const spots = <List<double>>[
        [.30, .38, .045],
        [.50, .29, .05],
        [.68, .38, .04],
        [.42, .46, .03],
        [.60, .47, .035],
        [.24, .49, .03],
        [.76, .49, .03],
      ];
      for (final s in spots) {
        canvas.drawCircle(Offset(w * s[0], h * s[1]), w * s[2], spot);
      }
    }
  }

  void _bracket(Canvas canvas, double w, double h, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * .05, h * .08, w * .22, h * .95),
        Radius.circular(w * .04),
      ),
      Paint()..color = const Color(0xFF7A5A3C),
    );
    for (var i = 0; i < 3; i++) {
      final top = h * (.2 + .24 * i);
      final left = w * .16;
      final right = left + w * (.78 - .09 * i);
      // Pale pore surface underneath.
      canvas.drawRRect(
        RRect.fromLTRBR(left + w * .02, top + h * .10, right - w * .02,
            top + h * .18, Radius.circular(h * .04)),
        Paint()..color = const Color(0xFFF3EBDD),
      );
      final shelf = RRect.fromLTRBR(
          left, top, right, top + h * .15, Radius.circular(h * .075));
      canvas.drawRRect(
        shelf,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _shade(color, 0.10 - i * 0.04),
              _shade(color, -0.10 - i * 0.04)
            ],
          ).createShader(shelf.outerRect),
      );
    }
  }

  void _puffball(Canvas canvas, double w, double h, Color color) {
    final center = Offset(w * .5, h * .58);
    final r = w * .3;
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          colors: [_shade(color, 0.1), _shade(color, -0.12)],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    final dot = Paint()..color = _shade(color, -0.14);
    for (var i = 0; i < 16; i++) {
      final a = i * 2.4;
      final d = r * 0.85 * ((i + .5) / 16).clamp(0.0, 1.0);
      canvas.drawCircle(
        center + Offset(d * math.cos(a), d * math.sin(a)),
        w * .012,
        dot,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * .5, h * .58 - r * .92),
          width: w * .06,
          height: h * .03),
      Paint()..color = _shade(color, -0.3),
    );
  }

  void _jelly(Canvas canvas, double w, double h, Color color) {
    final blob = Path()
      ..moveTo(w * .2, h * .6)
      ..cubicTo(w * .05, h * .35, w * .3, h * .12, w * .52, h * .2)
      ..cubicTo(w * .75, h * .08, w * .95, h * .35, w * .8, h * .62)
      ..cubicTo(w * .7, h * .85, w * .3, h * .88, w * .2, h * .6)
      ..close();
    canvas.drawPath(blob, Paint()..color = color.withAlpha(235));
    canvas.drawPath(
      Path()
        ..moveTo(w * .35, h * .62)
        ..quadraticBezierTo(w * .5, h * .34, w * .65, h * .62),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .02
        ..strokeCap = StrokeCap.round
        ..color = _shade(color, -0.15).withAlpha(160),
    );
    canvas.drawOval(
      Rect.fromLTWH(w * .26, h * .26, w * .2, h * .08),
      Paint()..color = const Color(0x60FFFFFF),
    );
  }

  void _club(Canvas canvas, double w, double h, Color color) {
    final base = Offset(w * .5, h * .9);
    const tips = <List<double>>[
      [.20, .30],
      [.35, .18],
      [.50, .12],
      [.66, .20],
      [.80, .32],
    ];
    for (final t in tips) {
      final tip = Offset(w * t[0], h * t[1]);
      final control = Offset((base.dx + tip.dx) / 2, (base.dy + tip.dy) / 2 + h * .08);
      canvas.drawPath(
        Path()
          ..moveTo(base.dx, base.dy)
          ..quadraticBezierTo(control.dx, control.dy, tip.dx, tip.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * .075
          ..color = color,
      );
      canvas.drawCircle(tip, w * .045, Paint()..color = _shade(color, 0.12));
    }
  }

  void _cup(Canvas canvas, double w, double h, Color color) {
    final bowl = Path()
      ..moveTo(w * .12, h * .42)
      ..quadraticBezierTo(w * .12, h * .88, w * .5, h * .88)
      ..quadraticBezierTo(w * .88, h * .88, w * .88, h * .42)
      ..close();
    canvas.drawPath(
      bowl,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_shade(color, -0.04), _shade(color, -0.16)],
        ).createShader(Rect.fromLTWH(0, h * .4, w, h * .5)),
    );
    final rim = Rect.fromLTRB(w * .12, h * .34, w * .88, h * .50);
    canvas.drawOval(rim, Paint()..color = _shade(color, 0.14));
    canvas.drawOval(rim.deflate(w * .03), Paint()..color = _shade(color, 0.04));
  }

  void _crust(Canvas canvas, double w, double h, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * .08, h * .45, w * .92, h * .85),
        Radius.circular(w * .15),
      ),
      Paint()..color = const Color(0xFF6E5238),
    );
    final patch = Paint()..color = color;
    canvas.drawOval(
        Rect.fromCenter(center: Offset(w * .3, h * .5), width: w * .34, height: h * .13),
        patch);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(w * .58, h * .53), width: w * .4, height: h * .14),
        Paint()..color = _shade(color, 0.08));
    canvas.drawOval(
        Rect.fromCenter(center: Offset(w * .78, h * .5), width: w * .24, height: h * .11),
        patch);
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.kind != kind || old.style.color != style.color || old.style.spots != style.spots;
}
