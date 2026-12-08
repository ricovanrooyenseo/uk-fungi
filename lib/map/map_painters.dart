import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import 'uk_map.dart';

Color hexColor(String hex) =>
    Color(int.parse('FF${hex.substring(1)}', radix: 16));

final Map<Biome, Color> mapBase = {
  Biome.grass: hexColor('#d3d3a0'),
  Biome.wood: hexColor('#c3cf92'),
  Biome.pine: hexColor('#b4c79a'),
  Biome.hills: hexColor('#d9cfa4'),
  Biome.mountain: hexColor('#cfc6c6'),
  Biome.heath: hexColor('#d3c4cd'),
  Biome.irish: hexColor('#cfd6a8'),
  Biome.wet: hexColor('#bccfa0'),
};
final Color mapDune = hexColor('#e8dcaa');
final Color mapSea = hexColor('#78a8bd');
final Color mapSeaNear = hexColor('#90bccb');
final Color mapRiver = hexColor('#a8cdd8');
final Color mapShadow = hexColor('#3f6f8a');
final Color mapOutline = hexColor('#3a3226');
final Color mapWave = hexColor('#9cc4d2');

class _Art {
  const _Art(this.rows, this.palette);
  final List<String> rows;
  final Map<String, String> palette;
}

const _tree = _Art(
  ['..0000..', '.011110.', '01211110', '01211110', '01111110', '01111110', '.011110.', '...33...'],
  {'0': '#2f4d33', '1': '#6e9b57', '2': '#a9cb7c', '3': '#5b4228'},
);
const _tree2 = _Art(
  ['........', '..0000..', '.011110.', '01211110', '01111110', '01111110', '.011110.', '...33...'],
  {'0': '#2f4d33', '1': '#6e9b57', '2': '#a9cb7c', '3': '#5b4228'},
);
const _pine = _Art(
  ['...00...', '..0110..', '..0120..', '.011110.', '.012110.', '01111110', '01111110', '...33...'],
  {'0': '#27473b', '1': '#4f8466', '2': '#7fb08b', '3': '#5b4228'},
);
const _hill = _Art(
  ['........', '..0000..', '.012110.', '.011110.', '01111110', '01111110', '00000000', '........'],
  {'0': '#6b4a2b', '1': '#c98f5a', '2': '#e8bd8c'},
);
const _mount = _Art(
  ['...00...', '..0220..', '..0220..', '.011110.', '.011110.', '01111110', '01111110', '00000000'],
  {'0': '#4b4658', '1': '#8c869c', '2': '#f4f2f7'},
);

/// Draws the whole map once. Everything is rectangles on a pixel grid, so it
/// stays sharp at any zoom.
class UkBasePainter extends CustomPainter {
  const UkBasePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / mapW, size.height / mapH);
    final p = Paint()..isAntiAlias = false;
    void rect(double x, double y, double w, double h, Color c) {
      p.color = c;
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), p);
    }

    void art(_Art a, double ox, double oy) {
      for (var y = 0; y < 8; y++) {
        final row = a.rows[y];
        for (var x = 0; x < 8; x++) {
          final ch = row[x];
          if (ch == '.') continue;
          rect(ox + x, oy + y, 1, 1, hexColor(a.palette[ch]!));
        }
      }
    }

    for (var ty = 0; ty < mapRows; ty++) {
      for (var tx = 0; tx < mapCols; tx++) {
        final t = ukMap.tiles[ty][tx];
        final ox = tx * tilePx;
        final oy = ty * tilePx;
        if (!t.water) {
          rect(ox, oy, 8, 8, t.dune ? mapDune : mapBase[t.biome]!);
          switch (t.sprite) {
            case Sprite.none:
              break;
            case Sprite.tree:
              art(_tree, ox, oy);
            case Sprite.tree2:
              art(_tree2, ox, oy);
            case Sprite.pine:
              art(_pine, ox, oy);
            case Sprite.hill:
              art(_hill, ox, oy);
            case Sprite.mount:
              art(_mount, ox, oy);
            case Sprite.tuft:
              for (var i = 0; i < 3; i++) {
                final x = (hashNoise(t.seed, i, 7) * 6).floor() + 1;
                final y = (hashNoise(t.seed, i, 8) * 5).floor() + 3;
                rect(ox + x, oy + y, 1, 2, hexColor('#a5b878'));
              }
            case Sprite.heather:
              for (var i = 0; i < 6; i++) {
                final x = (hashNoise(t.seed, i, 9) * 8).floor();
                final y = (hashNoise(t.seed, i, 10) * 8).floor();
                rect(ox + x, oy + y, 1, 1, hexColor('#9a6fa8'));
              }
            case Sprite.reeds:
              for (var i = 0; i < 3; i++) {
                final x = (hashNoise(t.seed, i, 14) * 6).floor() + 1;
                final y = (hashNoise(t.seed, i, 15) * 4).floor() + 2;
                rect(ox + x, oy + y, 1, 3, hexColor('#6f9a6a'));
              }
              rect(ox + 2, oy + 6, 3, 1, hexColor('#a8cdd8'));
            case Sprite.field:
              rect(ox, oy + 2, 8, 1, hexColor('#c1c98c'));
              rect(ox, oy + 5, 8, 1, hexColor('#c1c98c'));
              if (t.seed % 3 == 0) rect(ox + 3, oy, 1, 8, hexColor('#b4be82'));
          }
          if (ukMap.isWaterAt(tx, ty - 1)) rect(ox, oy, 8, 1, mapOutline);
          if (ukMap.isWaterAt(tx, ty + 1)) rect(ox, oy + 7, 8, 1, mapOutline);
          if (ukMap.isWaterAt(tx - 1, ty)) rect(ox, oy, 1, 8, mapOutline);
          if (ukMap.isWaterAt(tx + 1, ty)) rect(ox + 7, oy, 1, 8, mapOutline);
        } else {
          var near = false;
          for (var dx = -1; dx <= 1; dx++) {
            for (var dy = -1; dy <= 1; dy++) {
              if (ukMap.isLandAt(tx + dx, ty + dy)) near = true;
            }
          }
          rect(ox, oy, 8, 8, t.river ? mapRiver : (near ? mapSeaNear : mapSea));
          if (!t.river && !near && hashNoise(tx, ty, 4) < 0.35) {
            rect(ox + 2, oy + 5, 1, 1, mapWave);
            rect(ox + 3, oy + 4, 1, 1, mapWave);
            rect(ox + 4, oy + 5, 1, 1, mapWave);
            rect(ox + 5, oy + 4, 1, 1, mapWave);
            rect(ox + 6, oy + 5, 1, 1, mapWave);
          }
          if (ukMap.isLandAt(tx, ty - 1)) rect(ox, oy, 8, 2, mapShadow);
          if (ukMap.isLandAt(tx - 1, ty)) rect(ox, oy, 2, 8, mapShadow);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MapPin {
  const MapPin({
    required this.id,
    required this.x,
    required this.y,
    required this.selected,
  });

  final String id;
  final double x; // map pixels
  final double y;
  final bool selected;
}

const List<String> _pinSprite = [
  '.XXXXX.',
  'XXXXXXX',
  'XXXWWXX',
  'XXXWWXX',
  'XXXXXXX',
  '.XXXXX.',
  '..XXX..',
  '...X...',
];

/// Pins and the trail shrink as you zoom in, so they never cover the detail.
double pinFactor(double zoomScale) =>
    (1 / math.sqrt(zoomScale < 1 ? 1 : zoomScale)).clamp(0.3, 1.0).toDouble();

/// Fog, the trail between finds, and the pins. Redrawn when they change or
/// when the zoom changes.
class MapOverlayPainter extends CustomPainter {
  MapOverlayPainter({
    required this.pins,
    required this.fog,
    required this.zoom,
  }) : super(repaint: zoom);

  final ValueListenable<double> zoom;

  /// Oldest first, so the trail follows the order you found things.
  final List<MapPin> pins;
  final bool fog;

  static const double _reveal = 4.5 * tilePx;

  @override
  void paint(Canvas canvas, Size size) {
    final f = pinFactor(zoom.value);
    canvas.save();
    canvas.scale(size.width / mapW, size.height / mapH);
    final p = Paint()..isAntiAlias = false;

    if (fog) {
      for (var ty = 0; ty < mapRows; ty++) {
        for (var tx = 0; tx < mapCols; tx++) {
          final cx = (tx + 0.5) * tilePx;
          final cy = (ty + 0.5) * tilePx;
          var nearest = double.infinity;
          for (final pin in pins) {
            final d = math.sqrt(math.pow(cx - pin.x, 2) + math.pow(cy - pin.y, 2));
            if (d < nearest) nearest = d;
          }
          if (nearest < _reveal) continue;
          final soft = nearest < _reveal + 1.5 * tilePx;
          final a1 = soft ? 0.18 : 0.5;
          final a2 = soft ? 0.08 : 0.34;
          final ox = tx * tilePx;
          final oy = ty * tilePx;
          for (var sy = 0; sy < 2; sy++) {
            for (var sx = 0; sx < 2; sx++) {
              p.color = const Color(0xFF2F3A36)
                  .withAlpha((((sx + sy) % 2 == 0 ? a1 : a2) * 255).round());
              canvas.drawRect(
                  Rect.fromLTWH(ox + sx * 4, oy + sy * 4, 4, 4), p);
            }
          }
        }
      }
    }

    if (pins.length > 1) {
      final recent = pins.length > 40 ? pins.sublist(pins.length - 40) : pins;
      final path = Path()..moveTo(recent.first.x, recent.first.y);
      for (var i = 1; i < recent.length; i++) {
        // Right angles, like a path on an adventure map.
        path.lineTo(recent[i].x, recent[i - 1].y);
        path.lineTo(recent[i].x, recent[i].y);
      }
      final line = Paint()
        ..isAntiAlias = false
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.miter
        ..strokeCap = StrokeCap.square;
      canvas.drawPath(path, line
        ..color = const Color(0xFF6B4A3B)
        ..strokeWidth = 5 * f);
      canvas.drawPath(path, line
        ..color = const Color(0xFFEFC2B3)
        ..strokeWidth = 3 * f);
    }

    final cell = 2.0 * f;
    void sprite(MapPin pin) {
      final ox = (pin.x - 3.5 * cell).roundToDouble();
      final oy = (pin.y - 8 * cell).roundToDouble();
      final body = pin.selected ? const Color(0xFF2F4A3A) : const Color(0xFFB8782A);
      p.color = const Color(0xFF2C2A1C);
      for (var j = 0; j < 8; j++) {
        for (var i = 0; i < 7; i++) {
          if (_pinSprite[j][i] == '.') continue;
          for (final d in const [[-1, 0], [1, 0], [0, -1], [0, 1]]) {
            canvas.drawRect(
                Rect.fromLTWH(
                    ox + i * cell + d[0] * f, oy + j * cell + d[1] * f, cell, cell),
                p);
          }
        }
      }
      for (var j = 0; j < 8; j++) {
        for (var i = 0; i < 7; i++) {
          final ch = _pinSprite[j][i];
          if (ch == '.') continue;
          p.color = ch == 'W' ? const Color(0xFFF6F3EC) : body;
          canvas.drawRect(Rect.fromLTWH(ox + i * cell, oy + j * cell, cell, cell), p);
        }
      }
    }

    for (final pin in pins) {
      if (!pin.selected) sprite(pin);
    }
    for (final pin in pins) {
      if (pin.selected) sprite(pin);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MapOverlayPainter oldDelegate) => true;
}
