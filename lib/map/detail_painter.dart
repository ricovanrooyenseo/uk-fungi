import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'map_data.dart';
import 'map_real.dart';
import 'map_painters.dart'
    show
        hexColor,
        mapBase,
        mapDune,
        mapOutline,
        mapRiver,
        mapSea,
        mapSeaNear,
        mapShadow,
        mapWave;
import 'uk_map.dart';

/// Zoom at which the detailed layer takes over from the base map.
const double detailScale = 2.0;

/// A small pixel picture drawn one map pixel per character.
class _Mini {
  _Mini(this.rows, Map<String, String> palette)
      : colors = {
          for (final e in palette.entries) e.key: hexColor(e.value),
        };

  final List<String> rows;
  final Map<String, Color> colors;
  int get w => rows[0].length;
  int get h => rows.length;
}

final _tree = _Mini(
  ['..00..', '.0110.', '011210', '011110', '.0110.', '..33..'],
  {'0': '#2f4d33', '1': '#6e9b57', '2': '#a9cb7c', '3': '#5b4228'},
);
final _tree2 = _Mini(
  ['..00..', '.0110.', '011110', '011110', '.0110.', '..33..'],
  {'0': '#2f4d33', '1': '#7aa85f', '2': '#a9cb7c', '3': '#5b4228'},
);
final _pine = _Mini(
  ['..0..', '.010.', '.010.', '01110', '01210', '01110', '..3..'],
  {'0': '#27473b', '1': '#4f8466', '2': '#7fb08b', '3': '#5b4228'},
);
final _hill = _Mini(
  ['..000..', '.01210.', '0111110', '0000000'],
  {'0': '#6b4a2b', '1': '#c98f5a', '2': '#e8bd8c'},
);
final _peak = _Mini(
  ['...0...', '..020..', '..020..', '.01110.', '0111110', '0000000'],
  {'0': '#4b4658', '1': '#8c869c', '2': '#f4f2f7'},
);
final _house = _Mini(
  ['...0...', '..0R0..', '.0RRR0.', '0RRRRR0', '0WWWWW0', '0WWDWW0', '0000000'],
  {'0': '#3a2a1c', 'R': '#b4472f', 'W': '#f4ead0', 'D': '#6b4a2b'},
);

final Color _tuft = hexColor('#a5b878');
final Color _heather = hexColor('#9a6fa8');
final Color _gorse = hexColor('#d6b84a');
final Color _flowerW = hexColor('#f2ecd0');
final Color _flowerY = hexColor('#e6c35a');
final Color _hedge = hexColor('#c1c98c');
final Color _reed = hexColor('#6f9a6a');

const int _chunkCols = 4;
const int _chunkRows = 4;
const int _cellsX = fineCols ~/ _chunkCols;
const int _cellsY = fineRows ~/ _chunkRows;
const double _chunkW = _cellsX * cellPx;
const double _chunkH = _cellsY * cellPx;

class _Chunk {
  const _Chunk(this.ground, this.top);
  final ui.Picture ground;
  final ui.Picture top;
}

final Map<int, _Chunk> _chunks = {};

_Chunk _chunk(int cx, int cy) =>
    _chunks.putIfAbsent(cy * _chunkCols + cx, () => _buildChunk(cx, cy));

bool _land(int fx, int fy) => ukMap.isLandFine(fx, fy);

bool _coast(int fx, int fy) =>
    !_land(fx + 1, fy) ||
    !_land(fx - 1, fy) ||
    !_land(fx, fy + 1) ||
    !_land(fx, fy - 1);

/// Cells where a town's houses stand, kept clear of trees.
final Set<int> _placeCells = () {
  final out = <int>{};
  for (final p in ukMap.places) {
    final cx = p.px ~/ 4;
    final cy = p.py ~/ 4;
    for (var dx = -1; dx <= 1; dx++) {
      for (var dy = -1; dy <= 1; dy++) {
        out.add((cy + dy) * fineCols + (cx + dx));
      }
    }
  }
  return out;
}();

/// Points (x, y, width) along every river and lake line, in map pixels.
final List<List<int>> _riverDots = () {
  final out = <List<int>>[];
  void line(double lon1, double lat1, double lon2, double lat2, int w) {
    final a = lonLatToMap(lon1, lat1);
    final b = lonLatToMap(lon2, lat2);
    final n = math.max((b.x - a.x).abs(), (b.y - a.y).abs()).toInt() + 1;
    for (var k = 0; k <= n; k++) {
      final t = k / n;
      out.add([
        (a.x + (b.x - a.x) * t).floor(),
        (a.y + (b.y - a.y) * t).floor(),
        w,
      ]);
    }
  }

  if (ukMap.isReal) {
    // Accurate rivers: width, then x, y pairs in map pixels.
    for (final r in kRealRivers) {
      for (var i = 1; i + 3 < r.length; i += 2) {
        final x0 = r[i], y0 = r[i + 1], x1 = r[i + 2], y1 = r[i + 3];
        final n = math.max((x1 - x0).abs(), (y1 - y0).abs()) + 1;
        for (var k = 0; k <= n; k++) {
          out.add([
            x0 + ((x1 - x0) * k / n).round(),
            y0 + ((y1 - y0) * k / n).round(),
            r[0],
          ]);
        }
      }
    }
    return out;
  }
  for (final r in kRivers) {
    for (var i = 0; i < r.length - 1; i++) {
      line(r[i][0], r[i][1], r[i + 1][0], r[i + 1][1], 2);
    }
  }
  for (final l in kLakeLines) {
    line(l[0], l[1], l[2], l[3], l[4].toInt());
  }
  // Small lakes drawn as filled shapes.
  for (final poly in kLakePolys) {
    var minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
    for (final pt in poly) {
      final m = lonLatToMap(pt[0], pt[1]);
      minX = math.min(minX, m.x);
      maxX = math.max(maxX, m.x);
      minY = math.min(minY, m.y);
      maxY = math.max(maxY, m.y);
    }
    for (var y = minY.floor(); y <= maxY.ceil(); y++) {
      for (var x = minX.floor(); x <= maxX.ceil(); x++) {
        final ll = mapToLonLat(x + 0.5, y + 0.5);
        if (insidePolygon(ll.lon, ll.lat, poly)) out.add([x, y, 1]);
      }
    }
  }
  return out;
}();

/// Colour of a sea pixel inside a coast cell: shadow beside land to the north or west.
Color _seaPixel(int fx, int fy, int x, int y) {
  if (ukMap.maskAt(x, y - 1) != 0 || ukMap.maskAt(x - 1, y) != 0) {
    return mapShadow;
  }
  return mapSeaNear;
}

_Chunk _buildChunk(int cx, int cy) {
  final fx0 = cx * _cellsX;
  final fy0 = cy * _cellsY;
  final fx1 = fx0 + _cellsX;
  final fy1 = fy0 + _cellsY;
  final groundRec = ui.PictureRecorder();
  final g = Canvas(groundRec);
  final topRec = ui.PictureRecorder();
  final t = Canvas(topRec);
  final p = Paint()..isAntiAlias = false;

  void rect(Canvas c, num x, num y, num w, num h, Color col) {
    p.color = col;
    c.drawRect(
        Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
        p);
  }

  void art(_Mini a, int cxp, int byp) {
    final ox = cxp - a.w ~/ 2;
    final oy = byp - a.h;
    for (var j = 0; j < a.h; j++) {
      final row = a.rows[j];
      for (var i = 0; i < a.w; i++) {
        final ch = row[i];
        if (ch == '.') continue;
        rect(t, ox + i, oy + j, 1, 1, a.colors[ch]!);
      }
    }
  }

  // Ground: land colour with a little texture, sea with waves and a shadow.
  final real = ukMap.isReal;
  for (var fy = fy0; fy < fy1; fy++) {
    for (var fx = fx0; fx < fx1; fx++) {
      final x = fx * cellPx;
      final y = fy * cellPx;
      final state = real ? ukMap.cellState![fy][fx] : (_land(fx, fy) ? 1 : 0);
      if (state != 0) {
        final biome = ukMap.fineBiome[fy][fx];
        var base = mapBase[biome]!;
        if (biome == Biome.grass && _coast(fx, fy) && hashNoise(fx, fy, 5) < 0.5) {
          base = mapDune;
        }
        if (state == 2) {
          // Coast or lake inside this cell: draw it pixel by pixel.
          for (var j = 0; j < 4; j++) {
            for (var i = 0; i < 4; i++) {
              final v = ukMap.maskAt(fx * 4 + i, fy * 4 + j);
              rect(g, x + i, y + j, 1, 1,
                  v == 1 ? base : (v == 2 ? mapRiver : _seaPixel(fx, fy, fx * 4 + i, fy * 4 + j)));
            }
          }
          continue;
        }
        rect(g, x, y, cellPx, cellPx, base);
        final n = hashNoise(fx, fy, 11);
        if (n < 0.25 || n > 0.8) {
          final ox = (hashNoise(fx, fy, 12) * 2).floor();
          final oy = (hashNoise(fx, fy, 13) * 2).floor();
          final shade = n < 0.25
              ? Color.lerp(base, const Color(0xFFFFFFFF), 0.05)!
              : Color.lerp(base, const Color(0xFF000000), 0.06)!;
          rect(g, x + ox, y + oy, 2, 2, shade);
        }
      } else {
        var near = false;
        for (var dx = -2; dx <= 2 && !near; dx++) {
          for (var dy = -2; dy <= 2; dy++) {
            if (_land(fx + dx, fy + dy)) {
              near = true;
              break;
            }
          }
        }
        rect(g, x, y, cellPx, cellPx, near ? mapSeaNear : mapSea);
        if (!near && hashNoise(fx, fy, 4) < 0.3) {
          rect(g, x, y + 2, 1, 1, mapWave);
          rect(g, x + 1, y + 1, 1, 1, mapWave);
          rect(g, x + 2, y + 2, 1, 1, mapWave);
          rect(g, x + 3, y + 1, 1, 1, mapWave);
        }
        if (real) {
          // Shadow along land to the north and west, pixel by pixel.
          for (var i = 0; i < 4; i++) {
            if (ukMap.maskAt(fx * 4 + i, fy * 4 - 1) != 0) {
              rect(g, x + i, y, 1, 1, mapShadow);
            }
            if (ukMap.maskAt(fx * 4 - 1, fy * 4 + i) != 0) {
              rect(g, x, y + i, 1, 1, mapShadow);
            }
          }
        } else {
          if (_land(fx, fy - 1)) rect(g, x, y, cellPx, 1, mapShadow);
          if (_land(fx - 1, fy)) rect(g, x, y, 1, cellPx, mapShadow);
        }
      }
    }
  }

  // Trees, hills, mountains, heather and flowers.
  for (var fy = fy0; fy < fy1; fy++) {
    for (var fx = fx0; fx < fx1; fx++) {
      if (!_land(fx, fy)) continue;
      final key = fy * fineCols + fx;
      if (ukMap.riverCells.contains(key) || _placeCells.contains(key)) continue;
      final biome = ukMap.fineBiome[fy][fx];
      final coast = ukMap.isReal
          ? ukMap.cellState![fy][fx] != 1
          : _coast(fx, fy);
      final r = hashNoise(fx, fy, 2);
      final jx = (hashNoise(fx, fy, 22) * 3).floor() - 1;
      final jy = (hashNoise(fx, fy, 23) * 2).floor();
      final cxp = fx * 4 + 2 + jx;
      final byp = fy * 4 + 4 + jy;
      final x = fx * cellPx;
      final y = fy * cellPx;
      switch (biome) {
        case Biome.wood:
          if (!coast && r < 0.8) art(r < 0.4 ? _tree : _tree2, cxp, byp);
        case Biome.pine:
          if (!coast && r < 0.8) art(_pine, cxp, byp);
        case Biome.hills:
          if (!coast && r < 0.3) art(_hill, cxp, byp);
        case Biome.mountain:
          if (!coast && r < 0.42) art(r < 0.3 ? _peak : _hill, cxp, byp);
        case Biome.wet:
          if (coast) break;
          for (var i = 0; i < 3; i++) {
            rect(t, x + (hashNoise(fx, fy, 90 + i) * 4).floor(),
                y + (hashNoise(fx, fy, 95 + i) * 2).floor(), 1, 3, _reed);
          }
          if (r < 0.5) {
            rect(t, x + 1, y + 3, 2, 1, mapRiver);
          }
        case Biome.heath:
          for (var i = 0; i < 4; i++) {
            rect(t, x + (hashNoise(fx, fy, 30 + i) * 4).floor(),
                y + (hashNoise(fx, fy, 40 + i) * 4).floor(), 1, 1, _heather);
          }
          if (r < 0.3) {
            rect(t, x + (hashNoise(fx, fy, 50) * 4).floor(),
                y + (hashNoise(fx, fy, 51) * 4).floor(), 1, 1, _gorse);
          }
        case Biome.grass:
        case Biome.irish:
          if (coast) break;
          if (r < 0.06) {
            art(_tree2, cxp, byp);
          } else if (r < 0.30) {
            for (var i = 0; i < 2; i++) {
              rect(t, x + (hashNoise(fx, fy, 60 + i) * 4).floor(),
                  y + 1 + (hashNoise(fx, fy, 70 + i) * 3).floor(), 1, 1, _tuft);
            }
          } else if (r < 0.42) {
            rect(t, x + (hashNoise(fx, fy, 80) * 4).floor(),
                y + (hashNoise(fx, fy, 81) * 4).floor(), 1, 1,
                r < 0.36 ? _flowerW : _flowerY);
          }
          if (biome == Biome.grass && r > 0.45 && r < 0.6) {
            rect(t, x, y + 2, cellPx, 1, _hedge);
          }
      }
    }
  }

  // Rivers and lakes.
  final minX = fx0 * cellPx;
  final minY = fy0 * cellPx;
  final maxX = fx1 * cellPx;
  final maxY = fy1 * cellPx;
  for (final d in _riverDots) {
    if (d[0] < minX || d[0] >= maxX || d[1] < minY || d[1] >= maxY) continue;
    rect(t, d[0], d[1], d[2], d[2], mapRiver);
  }

  // Coast outline.
  if (real) {
    for (var y = fy0 * 4; y < fy1 * 4; y++) {
      for (var x = fx0 * 4; x < fx1 * 4; x++) {
        if (ukMap.maskAt(x, y) != 1) continue;
        if (ukMap.maskAt(x, y - 1) == 0 ||
            ukMap.maskAt(x, y + 1) == 0 ||
            ukMap.maskAt(x - 1, y) == 0 ||
            ukMap.maskAt(x + 1, y) == 0) {
          rect(t, x, y, 1, 1, mapOutline);
        }
      }
    }
  } else {
    for (var fy = fy0; fy < fy1; fy++) {
      for (var fx = fx0; fx < fx1; fx++) {
        if (!_land(fx, fy)) continue;
        final x = fx * cellPx;
        final y = fy * cellPx;
        if (!_land(fx, fy - 1)) rect(t, x, y, cellPx, 1, mapOutline);
        if (!_land(fx, fy + 1)) rect(t, x, y + cellPx - 1, cellPx, 1, mapOutline);
        if (!_land(fx - 1, fy)) rect(t, x, y, 1, cellPx, mapOutline);
        if (!_land(fx + 1, fy)) rect(t, x + cellPx - 1, y, 1, cellPx, mapOutline);
      }
    }
  }

  // Houses: more of them for bigger places.
  const offsets = [
    [0, 0],
    [-8, 2],
    [8, 1],
    [-4, -5],
    [5, -5],
  ];
  for (final place in ukMap.places) {
    final pcx = place.px ~/ 4;
    final pcy = place.py ~/ 4;
    if (pcx < fx0 || pcx >= fx1 || pcy < fy0 || pcy >= fy1) {
      continue;
    }
    // Few houses, so the real map's many towns do not crowd the picture.
    final count = switch (place.rank) {
      1 => 3,
      2 => 2,
      3 => 1,
      _ => 0,
    };
    for (var i = 0; i < count; i++) {
      art(_house, place.px + offsets[i][0], place.py + 5 + offsets[i][1]);
    }
  }

  return _Chunk(groundRec.endRecording(), topRec.endRecording());
}

/// The zoomed-in map: finer coast, rivers, small trees and hills, and houses.
/// Draws nothing until you zoom past [detailScale], and only builds the
/// parts of the map you are looking at.
class UkDetailPainter extends CustomPainter {
  UkDetailPainter({required this.controller}) : super(repaint: controller);

  final TransformationController controller;

  @override
  void paint(Canvas canvas, Size size) {
    final m = controller.value;
    if (m.getMaxScaleOnAxis() < detailScale) return;
    if (size.width <= 0 || size.height <= 0) return;
    final inv = Matrix4.inverted(m);
    final a = MatrixUtils.transformPoint(inv, Offset.zero);
    final b = MatrixUtils.transformPoint(inv, Offset(size.width, size.height));
    final kx = mapW / size.width;
    final ky = mapH / size.height;
    final left = math.min(a.dx, b.dx) * kx;
    final right = math.max(a.dx, b.dx) * kx;
    final top = math.min(a.dy, b.dy) * ky;
    final bottom = math.max(a.dy, b.dy) * ky;
    final c0 = (left / _chunkW).floor().clamp(0, _chunkCols - 1);
    final c1 = (right / _chunkW).floor().clamp(0, _chunkCols - 1);
    final r0 = (top / _chunkH).floor().clamp(0, _chunkRows - 1);
    final r1 = (bottom / _chunkH).floor().clamp(0, _chunkRows - 1);

    canvas.save();
    canvas.scale(size.width / mapW, size.height / mapH);
    for (var cy = r0; cy <= r1; cy++) {
      for (var cx = c0; cx <= c1; cx++) {
        canvas.drawPicture(_chunk(cx, cy).ground);
      }
    }
    for (var cy = r0; cy <= r1; cy++) {
      for (var cx = c0; cx <= c1; cx++) {
        canvas.drawPicture(_chunk(cx, cy).top);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant UkDetailPainter oldDelegate) => false;
}
