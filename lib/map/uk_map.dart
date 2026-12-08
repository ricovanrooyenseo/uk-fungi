import 'dart:math' as math;
import 'dart:typed_data';

import 'map_data.dart';
import 'map_real.dart';

/// A small, hand-made map of Britain and Ireland, built from coarse outlines
/// and drawn as chunky tiles. It is a drawn guide, not a survey: coastlines
/// and woods are stylised, so never use it to navigate.

const int mapCols = 44;
const int mapRows = 56;
const double tilePx = 8;
const double mapW = mapCols * tilePx;
const double mapH = mapRows * tilePx;

/// The zoomed-in detail view uses cells half the size of a base tile.
const int fineCols = mapCols * 2;
const int fineRows = mapRows * 2;
const double cellPx = tilePx / 2;
const double _k = 0.5807;
const double _s = mapCols / (12.8 * _k);

({double x, double y}) lonLatToMap(double lon, double lat) => (
      x: (lon + 10.8) * _k * _s * tilePx,
      y: (59.2 - lat) * _s * tilePx,
    );

({double lon, double lat}) mapToLonLat(double x, double y) => (
      lon: x / (tilePx * _k * _s) - 10.8,
      lat: 59.2 - y / (tilePx * _s),
    );

enum Biome { grass, wood, pine, hills, mountain, heath, irish, wet }

enum Sprite { none, tree, tree2, pine, hill, mount, tuft, heather, field, reeds }

class MapTile {
  const MapTile({
    required this.water,
    required this.river,
    required this.biome,
    required this.dune,
    required this.sprite,
    required this.seed,
  });

  final bool water;
  final bool river;
  final Biome biome;
  final bool dune;
  final Sprite sprite;
  final int seed;
}

/// Deterministic noise in [0, 1). The same map every run, on every device.
double hashNoise(int x, int y, int s) {
  final v = math.sin(x * 12.9898 + y * 78.233 + s * 37.719) * 43758.5453;
  return v - v.floorToDouble();
}

bool _inside(double lon, double lat, List<List<double>> p) {
  var c = false;
  for (var i = 0, j = p.length - 1; i < p.length; j = i++) {
    final a = p[i];
    final b = p[j];
    if ((a[1] > lat) != (b[1] > lat) &&
        lon < (b[0] - a[0]) * (lat - a[1]) / (b[1] - a[1]) + a[0]) {
      c = !c;
    }
  }
  return c;
}

Biome _biomeNamed(String n) {
  switch (n) {
    case 'wood':
      return Biome.wood;
    case 'pine':
      return Biome.pine;
    case 'hills':
      return Biome.hills;
    case 'mountain':
      return Biome.mountain;
    case 'heath':
      return Biome.heath;
    default:
      return Biome.grass;
  }
}

/// Which biome a spot belongs to. [nx] and [ny] only seed the ragged edge.
Biome _biomeAt(double lon, double lat, int nx, int ny, double edge) {
  ZoneData? best;
  var bd = 9.0;
  for (final z in kZones) {
    final d = math.sqrt(math.pow((lon - z.lon) * 0.6, 2) +
            math.pow(lat - z.lat, 2)) /
        z.r;
    if (d < 1 && d < bd) {
      bd = d;
      best = z;
    }
  }
  if (best != null) {
    if (bd > edge && hashNoise(nx, ny, 3) < 0.42) return Biome.grass;
    return _biomeNamed(best.biome);
  }
  return Biome.grass;
}

/// A named place, in map pixels.
class MapPlace {
  const MapPlace(this.name, this.px, this.py, this.rank);
  final String name;
  final int px;
  final int py;
  final int rank;

  /// Centre of the place in map pixels.
  double get x => px + 0.5;
  double get y => py + 0.5;
}

/// Point-in-polygon test, shared with the detail painter.
bool insidePolygon(double lon, double lat, List<List<double>> p) =>
    _inside(lon, lat, p);

/// Builds the base tiles (and their sprites) from a grid of tile kinds.
/// Kinds: 0 land (Britain), 1 land (Ireland), 2 sea, 3 river or lake.
List<List<MapTile>> _buildTiles(
    List<List<int>> kind, Biome Function(int tx, int ty) biomeOf) {
  bool waterK(int x, int y) {
    if (x < 0 || y < 0 || x >= mapCols || y >= mapRows) return true;
    return kind[y][x] >= 2;
  }

  final rows = <List<MapTile>>[];
  for (var ty = 0; ty < mapRows; ty++) {
    final row = <MapTile>[];
    for (var tx = 0; tx < mapCols; tx++) {
      final k = kind[ty][tx];
      final seed = (hashNoise(tx, ty, 1) * 1000).floor();
      if (k >= 2) {
        row.add(MapTile(
          water: true,
          river: k == 3,
          biome: Biome.grass,
          dune: false,
          sprite: Sprite.none,
          seed: seed,
        ));
        continue;
      }
      final biome = k == 1 ? Biome.irish : biomeOf(tx, ty);
      final coastal = waterK(tx + 1, ty) ||
          waterK(tx - 1, ty) ||
          waterK(tx, ty + 1) ||
          waterK(tx, ty - 1);
      final dune = coastal &&
          biome == Biome.grass &&
          k == 0 &&
          hashNoise(tx, ty, 5) < 0.5;
      final r = hashNoise(tx, ty, 2);
      var sprite = Sprite.none;
      switch (biome) {
        case Biome.wood:
          if (r < 0.75) sprite = r < 0.4 ? Sprite.tree : Sprite.tree2;
        case Biome.pine:
          if (r < 0.75) sprite = Sprite.pine;
        case Biome.hills:
          if (r < 0.6) sprite = Sprite.hill;
        case Biome.mountain:
          if (r < 0.8) sprite = Sprite.mount;
        case Biome.heath:
          sprite = Sprite.heather;
        case Biome.wet:
          if (r < 0.6) sprite = Sprite.reeds;
        case Biome.grass:
          if (r >= 0.14 && r < 0.45) {
            sprite = Sprite.field;
          } else if (r < 0.14) {
            sprite = Sprite.tuft;
          } else if (r > 0.93) {
            sprite = Sprite.tree2;
          }
        case Biome.irish:
          if (r < 0.14) sprite = Sprite.tuft;
      }
      row.add(MapTile(
        water: false,
        river: false,
        biome: biome,
        dune: dune,
        sprite: sprite,
        seed: seed,
      ));
    }
    rows.add(row);
  }
  return rows;
}

Biome _biomeLetter(String c) {
  switch (c) {
    case 'w':
      return Biome.wood;
    case 'p':
      return Biome.pine;
    case 'h':
      return Biome.hills;
    case 'm':
      return Biome.mountain;
    case 'e':
      return Biome.heath;
    case 't':
      return Biome.wet;
    default:
      return Biome.grass;
  }
}

/// The habitat names used elsewhere in the app, from a map biome.
String _habitatOf(Biome b, {required bool coast}) {
  switch (b) {
    case Biome.wood:
      return 'Broadleaf woodland';
    case Biome.pine:
      return 'Conifer woodland';
    case Biome.heath:
    case Biome.hills:
    case Biome.mountain:
      return 'Heath and moor';
    case Biome.wet:
      return 'Wetland';
    case Biome.grass:
    case Biome.irish:
      return coast ? 'Coast and dunes' : 'Grassland';
  }
}

class UkMap {
  UkMap._(
    this.tiles,
    this.fine,
    this.fineBiome,
    this.riverCells,
    this.places, {
    this.mask,
    this.cellState,
  });

  final List<List<MapTile>> tiles;

  /// Detail grid: 0 land (Britain), 1 land (Ireland), 2 sea.
  final List<List<int>> fine;
  final List<List<Biome>> fineBiome;

  /// Detail cells a river or lake passes through (key is fy * fineCols + fx).
  final Set<int> riverCells;
  final List<MapPlace> places;

  /// Accurate data only: one byte per map pixel (0 sea, 1 land, 2 lake), and for each
  /// detail cell 0 all sea, 1 all land, 2 mixed.
  final Uint8List? mask;
  final List<List<int>>? cellState;

  bool get isReal => mask != null;

  /// 0 sea, 1 land, 2 lake. Outside the map is sea. Accurate data only.
  int maskAt(int x, int y) {
    final m = mask;
    if (m == null || x < 0 || y < 0 || x >= kRealW || y >= kRealH) return 0;
    return m[y * kRealW + x];
  }

  bool isWaterAt(int tx, int ty) {
    if (tx < 0 || ty < 0 || tx >= mapCols || ty >= mapRows) return true;
    return tiles[ty][tx].water;
  }

  bool isLandAt(int tx, int ty) => !isWaterAt(tx, ty);

  bool isLandFine(int fx, int fy) {
    if (fx < 0 || fy < 0 || fx >= fineCols || fy >= fineRows) return false;
    return fine[fy][fx] < 2;
  }

  /// Land under a point in map pixels (uses the finest outline there is).
  bool isLandAtPixel(double x, double y) {
    if (isReal) return maskAt(x.floor(), y.floor()) == 1;
    return isLandFine((x / cellPx).floor(), (y / cellPx).floor());
  }

  /// A guess at the habitat at a point in map pixels, from the land cover.
  /// Empty if it is not on land. Only a rough guide (each cell is about 9 km).
  String habitatAt(double x, double y) {
    if (!isLandAtPixel(x, y)) return '';
    final fx = (x / cellPx).floor();
    final fy = (y / cellPx).floor();
    if (fx < 0 || fy < 0 || fx >= fineCols || fy >= fineRows) return '';
    final coast = !isLandFine(fx + 1, fy) ||
        !isLandFine(fx - 1, fy) ||
        !isLandFine(fx, fy + 1) ||
        !isLandFine(fx, fy - 1);
    return _habitatOf(fineBiome[fy][fx], coast: coast);
  }

  factory UkMap.build() {
    if (kHasRealMap && kRealRuns.isNotEmpty) return UkMap._buildReal();
    return UkMap._buildHand();
  }

  /// The accurate map, from the data written by tool/map/fetch_real_map.py.
  factory UkMap._buildReal() {
    final mask = Uint8List(kRealW * kRealH);
    var pos = 0;
    for (final r in kRealRuns) {
      final n = r ~/ 4;
      final v = r % 4;
      if (v != 0) mask.fillRange(pos, pos + n, v);
      pos += n;
    }

    // Detail cells: how much of each is land.
    final fine = List.generate(fineRows, (_) => List<int>.filled(fineCols, 2));
    final state = List.generate(fineRows, (_) => List<int>.filled(fineCols, 0));
    final cellPxI = cellPx.toInt();
    for (var fy = 0; fy < fineRows; fy++) {
      for (var fx = 0; fx < fineCols; fx++) {
        var any = 0;
        var pure = 0;
        for (var j = 0; j < cellPxI; j++) {
          final row = (fy * cellPxI + j) * kRealW + fx * cellPxI;
          for (var i = 0; i < cellPxI; i++) {
            final v = mask[row + i];
            if (v != 0) any++;
            if (v == 1) pure++;
          }
        }
        final total = cellPxI * cellPxI;
        fine[fy][fx] = any * 2 >= total ? 0 : 2;
        state[fy][fx] = any == 0 ? 0 : (pure == total ? 1 : 2);
      }
    }

    // Base tiles: land if at least half is land, water if mostly lake.
    final kind = List.generate(mapRows, (_) => List<int>.filled(mapCols, 2));
    final tilePxI = tilePx.toInt();
    for (var ty = 0; ty < mapRows; ty++) {
      for (var tx = 0; tx < mapCols; tx++) {
        var land = 0;
        var lake = 0;
        for (var j = 0; j < tilePxI; j++) {
          final row = (ty * tilePxI + j) * kRealW + tx * tilePxI;
          for (var i = 0; i < tilePxI; i++) {
            final v = mask[row + i];
            if (v == 1) land++;
            if (v == 2) lake++;
          }
        }
        final half = tilePxI * tilePxI ~/ 2;
        if (lake >= half && lake > land) {
          kind[ty][tx] = 3;
        } else if (land + lake >= half) {
          kind[ty][tx] = 0;
        }
      }
    }

    // Biome per detail cell, from the land cover and elevation.
    final fineBiome = List.generate(
        fineRows, (_) => List<Biome>.filled(fineCols, Biome.grass));
    for (var fy = 0; fy < fineRows; fy++) {
      for (var fx = 0; fx < fineCols; fx++) {
        final i = fy * fineCols + fx;
        if (i < kRealBiomes.length && fine[fy][fx] < 2) {
          fineBiome[fy][fx] = _biomeLetter(kRealBiomes[i]);
        }
      }
    }

    // A base tile takes the most common biome of its four detail cells.
    Biome tileBiome(int tx, int ty) {
      final counts = <Biome, int>{};
      for (var j = 0; j < 2; j++) {
        for (var i = 0; i < 2; i++) {
          final fx = tx * 2 + i;
          final fy = ty * 2 + j;
          if (fine[fy][fx] >= 2) continue;
          final b = fineBiome[fy][fx];
          counts[b] = (counts[b] ?? 0) + 1;
        }
      }
      var best = Biome.grass;
      var bn = 0;
      for (final e in counts.entries) {
        if (e.value > bn) {
          bn = e.value;
          best = e.key;
        }
      }
      return best;
    }

    final tiles = _buildTiles(kind, tileBiome);

    // Detail cells under rivers, so woods do not grow in them.
    final riverCells = <int>{};
    for (final r in kRealRivers) {
      for (var i = 1; i + 3 < r.length; i += 2) {
        final x0 = r[i], y0 = r[i + 1], x1 = r[i + 2], y1 = r[i + 3];
        final n = math.max((x1 - x0).abs(), (y1 - y0).abs()) + 1;
        for (var k = 0; k <= n; k++) {
          final x = x0 + ((x1 - x0) * k / n).round();
          final y = y0 + ((y1 - y0) * k / n).round();
          final fx = x ~/ cellPxI;
          final fy = y ~/ cellPxI;
          if (fx >= 0 && fy >= 0 && fx < fineCols && fy < fineRows) {
            riverCells.add(fy * fineCols + fx);
          }
        }
      }
    }

    return UkMap._(
      tiles,
      fine,
      fineBiome,
      riverCells,
      [for (final p in kRealPlaces) MapPlace(p.name, p.x, p.y, p.rank)],
      mask: mask,
      cellState: state,
    );
  }

  /// The hand-drawn map, used until real data has been fetched.
  factory UkMap._buildHand() {
    // Detail grid first: the base tiles are made from it.
    final fine = List.generate(fineRows, (_) => List<int>.filled(fineCols, 2));
    for (var fy = 0; fy < fineRows; fy++) {
      for (var fx = 0; fx < fineCols; fx++) {
        final ll = mapToLonLat((fx + 0.5) * cellPx, (fy + 0.5) * cellPx);
        var k = 2;
        if (_inside(ll.lon, ll.lat, kGb)) {
          k = 0;
        } else if (_inside(ll.lon, ll.lat, kIe)) {
          k = 1;
        } else {
          for (final isle in kIslands) {
            if (_inside(ll.lon, ll.lat, isle)) {
              k = 0;
              break;
            }
          }
        }
        fine[fy][fx] = k;
      }
    }

    // 0 land (Britain), 1 land (Ireland), 2 sea, 3 river
    final kind = List.generate(mapRows, (_) => List<int>.filled(mapCols, 2));
    for (var ty = 0; ty < mapRows; ty++) {
      for (var tx = 0; tx < mapCols; tx++) {
        var land = 0;
        var irish = 0;
        for (var j = 0; j < 2; j++) {
          for (var i = 0; i < 2; i++) {
            final k = fine[ty * 2 + j][tx * 2 + i];
            if (k < 2) land++;
            if (k == 1) irish++;
          }
        }
        if (land >= 2) kind[ty][tx] = irish * 2 > land ? 1 : 0;
      }
    }
    for (final r in kBaseRivers) {
      for (var i = 0; i < r.length - 1; i++) {
        final a = lonLatToMap(r[i][0], r[i][1]);
        final b = lonLatToMap(r[i + 1][0], r[i + 1][1]);
        final x0 = a.x / tilePx, y0 = a.y / tilePx;
        final x1 = b.x / tilePx, y1 = b.y / tilePx;
        final n = (math.max((x1 - x0).abs(), (y1 - y0).abs()) * 3).toInt() + 1;
        for (var k = 0; k <= n; k++) {
          final t = k / n;
          final x = (x0 + (x1 - x0) * t).floor();
          final y = (y0 + (y1 - y0) * t).floor();
          if (x >= 0 && y >= 0 && x < mapCols && y < mapRows && kind[y][x] == 0) {
            kind[y][x] = 3;
          }
        }
      }
    }

    final tiles = _buildTiles(kind, (tx, ty) {
      final ll = mapToLonLat((tx + 0.5) * tilePx, (ty + 0.5) * tilePx);
      return _biomeAt(ll.lon, ll.lat, tx, ty, 0.7);
    });

    // Biome per detail cell, with its own ragged edge.
    final fineBiome = List.generate(
        fineRows, (_) => List<Biome>.filled(fineCols, Biome.grass));
    for (var fy = 0; fy < fineRows; fy++) {
      for (var fx = 0; fx < fineCols; fx++) {
        final k = fine[fy][fx];
        if (k == 2) continue;
        if (k == 1) {
          fineBiome[fy][fx] = Biome.irish;
          continue;
        }
        final ll = mapToLonLat((fx + 0.5) * cellPx, (fy + 0.5) * cellPx);
        fineBiome[fy][fx] = _biomeAt(ll.lon, ll.lat, fx, fy, 0.6);
      }
    }

    // Detail cells under rivers and lakes, so woods do not grow in them.
    final riverCells = <int>{};
    void mark(double x, double y) {
      final fx = (x / cellPx).floor();
      final fy = (y / cellPx).floor();
      if (fx >= 0 && fy >= 0 && fx < fineCols && fy < fineRows) {
        riverCells.add(fy * fineCols + fx);
      }
    }

    for (final r in kRivers) {
      for (var i = 0; i < r.length - 1; i++) {
        final a = lonLatToMap(r[i][0], r[i][1]);
        final b = lonLatToMap(r[i + 1][0], r[i + 1][1]);
        final n = math.max((b.x - a.x).abs(), (b.y - a.y).abs()).toInt() + 1;
        for (var k = 0; k <= n; k++) {
          final t = k / n;
          mark(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);
        }
      }
    }
    for (final l in kLakeLines) {
      final a = lonLatToMap(l[0], l[1]);
      final b = lonLatToMap(l[2], l[3]);
      final n = math.max((b.x - a.x).abs(), (b.y - a.y).abs()).toInt() + 1;
      for (var k = 0; k <= n; k++) {
        final t = k / n;
        mark(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);
      }
    }

    return UkMap._(tiles, fine, fineBiome, riverCells, [
      for (final p in kPlaces)
        MapPlace(p.name, p.gx * cellPx.toInt() + 2, p.gy * cellPx.toInt() + 2, p.rank),
    ]);
  }
}

final UkMap ukMap = UkMap.build();
