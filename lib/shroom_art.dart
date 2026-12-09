import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Simple line drawings used by the help sheets and the glossary. They show the
/// idea, not a real species: one shape per word, drawn in the app's own colours.
enum Art {
  capDomed,
  capFlat,
  capFunnel,
  capBell,
  capBump,
  underGills,
  underPores,
  underSpines,
  underVeins,
  underSmooth,
  attachRun,
  attachJoin,
  attachFree,
  ringYes,
  ringNo,
  cupYes,
  cupNo,
  anatomy,
  sizeS,
  sizeM,
  sizeL,
  sizeX,
  sporePrint,
  stainNone,
  stainYellow,
  stainRed,
  stainBlue,
  stainBrown,
}

class ShroomArt extends StatelessWidget {
  const ShroomArt(this.art, {super.key, this.size = 64});

  final Art art;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ArtPainter(
          art,
          line: scheme.onSurface,
          fill: scheme.primary,
        ),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.art, {required this.line, required this.fill});

  final Art art;
  final Color line;
  final Color fill;

  late Canvas _c;
  late Size _s;

  // Everything is drawn on a 100 by 100 grid, then scaled to fit.
  double _x(double v) => v * _s.width / 100;
  double _y(double v) => v * _s.height / 100;

  Paint get _stroke => Paint()
    ..color = line.withAlpha(210)
    ..style = PaintingStyle.stroke
    ..strokeWidth = _s.width / 100 * 2
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  Paint _fill(Color c, int alpha) => Paint()
    ..color = c.withAlpha(alpha)
    ..style = PaintingStyle.fill;

  void _shape(Path p, {Color? color, int alpha = 70}) {
    _c.drawPath(p, _fill(color ?? fill, alpha));
    _c.drawPath(p, _stroke);
  }

  Path _poly(List<double> pts) {
    final p = Path()..moveTo(_x(pts[0]), _y(pts[1]));
    for (var i = 2; i < pts.length; i += 2) {
      p.lineTo(_x(pts[i]), _y(pts[i + 1]));
    }
    return p..close();
  }

  Path _cubic(double x0, double y0, List<List<double>> segs) {
    final p = Path()..moveTo(_x(x0), _y(y0));
    for (final s in segs) {
      p.cubicTo(_x(s[0]), _y(s[1]), _x(s[2]), _y(s[3]), _x(s[4]), _y(s[5]));
    }
    return p..close();
  }

  void _ground() {
    _c.drawLine(Offset(_x(14), _y(93)), Offset(_x(86), _y(93)),
        _stroke..color = line.withAlpha(90));
  }

  void _stem(double top, {double bottom = 92, double half = 5}) {
    _shape(_poly([50 - half, top, 50 + half, top, 50 + half, bottom, 50 - half, bottom]),
        color: line, alpha: 28);
  }

  // Cap outlines, side on.
  Path _domed() => _cubic(14, 50, [
        [14, 14, 86, 14, 86, 50]
      ]);

  Path _flat() => Path()
    ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTRB(_x(12), _y(38), _x(88), _y(50)), Radius.circular(_x(6))));

  Path _funnel() => Path()
    ..moveTo(_x(10), _y(30))
    ..quadraticBezierTo(_x(50), _y(62), _x(90), _y(30))
    ..quadraticBezierTo(_x(84), _y(42), _x(60), _y(56))
    ..lineTo(_x(40), _y(56))
    ..quadraticBezierTo(_x(16), _y(42), _x(10), _y(30))
    ..close();

  Path _bell() => _cubic(28, 52, [
        [26, 22, 44, 8, 50, 8],
        [56, 8, 74, 22, 72, 52],
      ]);

  Path _bump() => _cubic(12, 50, [
        [12, 30, 36, 28, 44, 27],
        [46, 16, 54, 16, 56, 27],
        [64, 28, 88, 30, 88, 50],
      ]);

  void _sideCap(Path cap, {double stemTop = 50}) {
    _stem(stemTop);
    _shape(cap);
    _ground();
  }

  /// A cap cut in half, with gills under it, for the attachment drawings.
  /// [innerY] is how far down the stem the inner edge of each gill reaches, and
  /// [gapX] is the space between the gill and the stem.
  void _gillSection(double innerY, {required double gapX}) {
    _stem(44);
    _shape(_domed());
    // Right and left gills as wedges, mirrored.
    for (final m in [1.0, -1.0]) {
      double mx(double v) => 50 + m * (v - 50);
      final p = Path()
        ..moveTo(_x(mx(50 + gapX)), _y(50))
        ..lineTo(_x(mx(84)), _y(50))
        ..lineTo(_x(mx(84)), _y(57))
        ..lineTo(_x(mx(50 + gapX)), _y(innerY))
        ..close();
      _shape(p, alpha: 120);
    }
    _ground();
  }

  void _gillDiscs() {
    final c = Offset(_x(50), _y(50));
    final r = _x(38);
    _c.drawCircle(c, r, _fill(fill, 40));
    _c.drawCircle(c, r, _stroke);
    for (var i = 0; i < 24; i++) {
      final a = i * math.pi * 2 / 24;
      _c.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * _x(9),
        c + Offset(math.cos(a), math.sin(a)) * _x(36),
        _stroke..strokeWidth = _x(1.2),
      );
    }
    _c.drawCircle(c, _x(7), _stroke);
  }

  void _poreDisc() {
    final c = Offset(_x(50), _y(50));
    _c.drawCircle(c, _x(38), _fill(fill, 40));
    _c.drawCircle(c, _x(38), _stroke);
    for (var i = -4; i <= 4; i++) {
      for (var j = -4; j <= 4; j++) {
        final dx = i * 8.0 + (j.isOdd ? 4 : 0), dy = j * 8.0;
        if (math.sqrt(dx * dx + dy * dy) < 31) {
          _c.drawCircle(Offset(_x(50 + dx), _y(50 + dy)), _x(1.8),
              _fill(line, 190));
        }
      }
    }
  }

  void _veinDisc() {
    final c = Offset(_x(50), _y(50));
    _c.drawCircle(c, _x(38), _fill(fill, 40));
    _c.drawCircle(c, _x(38), _stroke);
    final p = _stroke..strokeWidth = _x(1.4);
    for (var i = 0; i < 9; i++) {
      final a = i * math.pi * 2 / 9;
      final mid = c + Offset(math.cos(a), math.sin(a)) * _x(22);
      final out = c + Offset(math.cos(a - 0.22), math.sin(a - 0.22)) * _x(34);
      final out2 = c + Offset(math.cos(a + 0.22), math.sin(a + 0.22)) * _x(34);
      _c.drawLine(c + Offset(math.cos(a), math.sin(a)) * _x(8), mid, p);
      _c.drawLine(mid, out, p);
      _c.drawLine(mid, out2, p);
    }
  }

  void _smoothDisc() {
    final c = Offset(_x(50), _y(50));
    _c.drawCircle(c, _x(38), _fill(fill, 40));
    _c.drawCircle(c, _x(38), _stroke);
  }

  void _spines() {
    _stem(50, bottom: 92);
    _shape(_domed().shift(Offset(0, _y(4))));
    for (var x = 24.0; x <= 76; x += 7) {
      _c.drawLine(Offset(_x(x), _y(54)), Offset(_x(x), _y(64)),
          _stroke..strokeWidth = _x(1.6));
    }
    _ground();
  }

  void _ring(bool on) {
    _stem(30, bottom: 92);
    final cap = _cubic(26, 34, [
      [26, 6, 74, 6, 74, 34]
    ]);
    _shape(cap);
    if (on) {
      final skirt = Path()
        ..moveTo(_x(40), _y(52))
        ..quadraticBezierTo(_x(50), _y(58), _x(60), _y(52))
        ..lineTo(_x(66), _y(62))
        ..quadraticBezierTo(_x(50), _y(72), _x(34), _y(62))
        ..close();
      _shape(skirt, alpha: 120);
    }
    _ground();
  }

  void _cup(bool on) {
    _stem(30, bottom: on ? 80 : 92);
    _shape(_cubic(26, 34, [
      [26, 6, 74, 6, 74, 34]
    ]));
    if (on) {
      final sack = Path()
        ..moveTo(_x(32), _y(93))
        ..cubicTo(_x(26), _y(76), _x(36), _y(66), _x(43), _y(66))
        ..lineTo(_x(46), _y(72))
        ..lineTo(_x(50), _y(66))
        ..lineTo(_x(54), _y(72))
        ..lineTo(_x(57), _y(66))
        ..cubicTo(_x(64), _y(66), _x(74), _y(76), _x(68), _y(93))
        ..close();
      _shape(sack, alpha: 120);
    }
    _ground();
  }

  void _anatomy() {
    _stem(40, bottom: 80);
    // Gills under the cap.
    for (var x = 24.0; x <= 76; x += 5) {
      _c.drawLine(Offset(_x(x), _y(40)), Offset(_x(x), _y(47)),
          _stroke..strokeWidth = _x(1.1));
    }
    _shape(_cubic(14, 40, [
      [14, 6, 86, 6, 86, 40]
    ]));
    final skirt = Path()
      ..moveTo(_x(41), _y(54))
      ..quadraticBezierTo(_x(50), _y(59), _x(59), _y(54))
      ..lineTo(_x(64), _y(62))
      ..quadraticBezierTo(_x(50), _y(70), _x(36), _y(62))
      ..close();
    _shape(skirt, alpha: 120);
    final sack = Path()
      ..moveTo(_x(32), _y(93))
      ..cubicTo(_x(26), _y(80), _x(36), _y(72), _x(43), _y(72))
      ..lineTo(_x(46), _y(77))
      ..lineTo(_x(50), _y(72))
      ..lineTo(_x(54), _y(77))
      ..lineTo(_x(57), _y(72))
      ..cubicTo(_x(64), _y(72), _x(74), _y(80), _x(68), _y(93))
      ..close();
    _shape(sack, alpha: 120);
    _ground();
  }

  /// Four circles that grow in size, with the [n]th one picked out.
  void _sizeLadder(int n) {
    const radii = [4.5, 8.0, 12.0, 16.5];
    var x = 3.0;
    for (var i = 0; i < 4; i++) {
      final r = radii[i];
      final c = Offset(_x(x + r), _y(66));
      final on = i == n;
      _c.drawCircle(c, _x(r), _fill(fill, on ? 160 : 24));
      _c.drawCircle(
          c, _x(r), _stroke..color = line.withAlpha(on ? 230 : 110));
      x += r * 2 + 4;
    }
    _c.drawLine(Offset(_x(6), _y(88)), Offset(_x(94), _y(88)),
        _stroke..color = line.withAlpha(90));
  }

  /// A cap lying gills down on paper that is half white and half dark, with the
  /// print it leaves behind.
  void _sporePrint() {
    const paper = Rect.fromLTRB(10, 22, 90, 78);
    final left = Rect.fromLTRB(_x(paper.left), _y(paper.top), _x(50), _y(paper.bottom));
    final right = Rect.fromLTRB(_x(50), _y(paper.top), _x(paper.right), _y(paper.bottom));
    _c.drawRect(left, Paint()..color = const Color(0xFFF4F1E8));
    _c.drawRect(right, Paint()..color = const Color(0xFF3B3B3B));
    final c = Offset(_x(50), _y(50));
    final p = Paint()
      ..color = const Color(0xFFC08C62).withAlpha(190)
      ..strokeWidth = _x(2.2)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 20; i++) {
      final a = i * math.pi * 2 / 20;
      _c.drawLine(c + Offset(math.cos(a), math.sin(a)) * _x(6),
          c + Offset(math.cos(a), math.sin(a)) * _x(22), p);
    }
    _c.drawRect(
        Rect.fromLTRB(_x(paper.left), _y(paper.top), _x(paper.right), _y(paper.bottom)),
        _stroke);
  }

  /// A cap and stem scratched or cut, with a patch of [colour] where the flesh
  /// changed. Null means no change.
  void _stained(Color? colour) {
    _stem(50);
    _shape(_domed());
    if (colour != null) {
      _c.drawOval(
          Rect.fromLTRB(_x(43), _y(58), _x(57), _y(84)), _fill(colour, 220));
      _c.drawLine(
          Offset(_x(26), _y(40)),
          Offset(_x(40), _y(30)),
          Paint()
            ..color = colour.withAlpha(230)
            ..strokeWidth = _x(5)
            ..strokeCap = StrokeCap.round);
    }
    _ground();
  }

  @override
  void paint(Canvas canvas, Size size) {
    _c = canvas;
    _s = size;
    switch (art) {
      case Art.capDomed:
        _sideCap(_domed());
      case Art.capFlat:
        _sideCap(_flat());
      case Art.capFunnel:
        _sideCap(_funnel(), stemTop: 54);
      case Art.capBell:
        _sideCap(_bell());
      case Art.capBump:
        _sideCap(_bump());
      case Art.underGills:
        _gillDiscs();
      case Art.underPores:
        _poreDisc();
      case Art.underSpines:
        _spines();
      case Art.underVeins:
        _veinDisc();
      case Art.underSmooth:
        _smoothDisc();
      case Art.attachRun:
        _gillSection(78, gapX: 5);
      case Art.attachJoin:
        _gillSection(62, gapX: 5);
      case Art.attachFree:
        _gillSection(60, gapX: 12);
      case Art.ringYes:
        _ring(true);
      case Art.ringNo:
        _ring(false);
      case Art.cupYes:
        _cup(true);
      case Art.cupNo:
        _cup(false);
      case Art.anatomy:
        _anatomy();
      case Art.sizeS:
        _sizeLadder(0);
      case Art.sizeM:
        _sizeLadder(1);
      case Art.sizeL:
        _sizeLadder(2);
      case Art.sizeX:
        _sizeLadder(3);
      case Art.sporePrint:
        _sporePrint();
      case Art.stainNone:
        _stained(null);
      case Art.stainYellow:
        _stained(const Color(0xFFE3C21F));
      case Art.stainRed:
        _stained(const Color(0xFFD0453B));
      case Art.stainBlue:
        _stained(const Color(0xFF3B86B8));
      case Art.stainBrown:
        _stained(const Color(0xFF6B4A2E));
    }
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.art != art || old.line != line || old.fill != fill;
}
