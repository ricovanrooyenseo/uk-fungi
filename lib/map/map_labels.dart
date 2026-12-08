import 'package:flutter/material.dart';

import 'detail_painter.dart' show detailScale;
import 'map_data.dart';
import 'uk_map.dart';

enum _Kind { country, sea, city, town, region }

class _Label {
  const _Label({
    required this.text,
    required this.x,
    required this.y,
    required this.kind,
    required this.priority,
    required this.minScale,
    required this.maxScale,
    this.rank = 0,
  });

  final String text;
  final double x; // map pixels
  final double y;
  final _Kind kind;

  /// Lower is placed first, so bigger names win when labels collide.
  final double priority;
  final double minScale;
  final double maxScale;

  /// 1 to 4 for towns and cities, 0 for everything else.
  final int rank;
}

final List<_Label> _labels = () {
  final out = <_Label>[];
  for (final c in kCountries) {
    final m = lonLatToMap(c.lon, c.lat);
    out.add(_Label(
        text: c.name,
        x: m.x,
        y: m.y,
        kind: _Kind.country,
        priority: 0,
        minScale: 0,
        maxScale: 2.6));
  }
  for (final c in kSeas) {
    final m = lonLatToMap(c.lon, c.lat);
    out.add(_Label(
        text: c.name,
        x: m.x,
        y: m.y,
        kind: _Kind.sea,
        priority: 1,
        minScale: 0,
        maxScale: 2.6));
  }
  for (var i = 0; i < ukMap.places.length; i++) {
    final p = ukMap.places[i];
    final minScale = switch (p.rank) {
      1 => i < 8 ? 1.0 : 1.4,
      2 => 1.8,
      3 => 2.8,
      _ => 4.0,
    };
    out.add(_Label(
        text: p.name,
        x: p.x,
        y: p.y,
        kind: p.rank <= 2 ? _Kind.city : _Kind.town,
        priority: p.rank + 1.0,
        minScale: minScale,
        maxScale: 100,
        rank: p.rank));
  }
  for (final r in kRegions) {
    final m = lonLatToMap(r.lon, r.lat);
    out.add(_Label(
        text: r.name,
        x: m.x,
        y: m.y,
        kind: _Kind.region,
        priority: 2.5,
        minScale: 2.2,
        maxScale: 100));
  }
  // Stable order: by priority, then as listed.
  final indexed = [for (var i = 0; i < out.length; i++) (i, out[i])];
  indexed.sort((a, b) {
    final c = a.$2.priority.compareTo(b.$2.priority);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}();

final Map<String, TextPainter> _cache = {};

TextStyle _style(_Kind kind, bool stroke) {
  final (size, weight, italic, spacing, color) = switch (kind) {
    _Kind.country => (15.0, FontWeight.w800, false, 4.0, const Color(0xA62C2A1C)),
    _Kind.sea => (11.0, FontWeight.w600, true, 2.0, const Color(0xFF2E5F7A)),
    _Kind.city => (12.5, FontWeight.w800, false, 0.0, const Color(0xFF2C2A1C)),
    _Kind.town => (11.0, FontWeight.w700, false, 0.0, const Color(0xFF3A3226)),
    _Kind.region => (11.0, FontWeight.w700, true, 0.5, const Color(0xFF2F5D3A)),
  };
  final halo = kind == _Kind.sea
      ? const Color(0xB378A8BD)
      : const Color(0xE6F3EEDD);
  return TextStyle(
    fontSize: size,
    fontWeight: weight,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    letterSpacing: spacing,
    height: 1.1,
    color: stroke ? null : color,
    foreground: stroke
        ? (Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..color = halo)
        : null,
  );
}

TextPainter _painter(String text, _Kind kind, bool stroke) {
  return _cache.putIfAbsent('${kind.index}|$stroke|$text', () {
    return TextPainter(
      text: TextSpan(text: text, style: _style(kind, stroke)),
      textDirection: TextDirection.ltr,
    )..layout();
  });
}

/// Place names, drawn on top of the map at a fixed size so they stay readable
/// at every zoom. Small names appear as you zoom in.
class MapLabelsPainter extends CustomPainter {
  MapLabelsPainter({required this.controller}) : super(repaint: controller);

  final TransformationController controller;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final m = controller.value;
    final s = m.getMaxScaleOnAxis();
    final kx = size.width / mapW;
    final ky = size.height / mapH;
    final detail = s >= detailScale;
    final view = (Offset.zero & size).inflate(30);
    final placed = <Rect>[];
    final fill = Paint()..color = const Color(0xFFB8782A);
    final edge = Paint()..color = const Color(0xFF2C2A1C);

    for (final l in _labels) {
      if (s < l.minScale || s >= l.maxScale) continue;
      final pos = MatrixUtils.transformPoint(m, Offset(l.x * kx, l.y * ky));
      if (!view.contains(pos)) continue;
      final face = _painter(l.text, l.kind, false);
      final halo = _painter(l.text, l.kind, true);
      final isPlace = l.rank > 0;
      Rect box;
      if (isPlace) {
        // Sit below the houses when zoomed in, below the marker otherwise.
        final below = detail ? (l.rank == 1 ? 9.0 : 6.0) * kx * s : 7.0;
        box = Rect.fromLTWH(pos.dx - face.width / 2, pos.dy + below + 1,
            face.width, face.height);
      } else {
        box = Rect.fromCenter(
            center: pos, width: face.width, height: face.height);
      }
      final test = box.inflate(3);
      if (placed.any((r) => r.overlaps(test))) continue;
      placed.add(box);
      if (isPlace && !detail) {
        canvas.drawRect(
            Rect.fromCenter(center: pos, width: 8, height: 8), edge);
        canvas.drawRect(
            Rect.fromCenter(center: pos, width: 5, height: 5), fill);
      }
      halo.paint(canvas, box.topLeft);
      face.paint(canvas, box.topLeft);
    }
  }

  @override
  bool shouldRepaint(covariant MapLabelsPainter oldDelegate) => false;
}
