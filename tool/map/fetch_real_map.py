#!/usr/bin/env python3
"""Build an accurate version of the map from free open data.

Run it on your own PC (it needs internet), from the project folder:

    pip install pillow
    python tool/map/fetch_real_map.py

What it uses (all free, no sign-in):
  * Natural Earth (public domain): coastline and islands, rivers, lakes, towns.
  * Terrain Tiles on AWS (Mapzen/Tilezen, open data): elevation, for hills and mountains.
  * Corine Land Cover 2018 (EEA / Copernicus, free to use with credit): woods, heath, wetland.

It writes lib/map/map_real.dart. The app uses that file when it has data and
falls back to the hand-drawn map when it is empty. Downloads are cached in
tool/map/cache so a re-run is quick.

Useful options:
    --skip-landcover     use only elevation (and the hand-made zones) for habitats
    --skip-elevation     skip the terrain download
    --clc-tile N         land cover image size in pixels (default 2000; try 800 if the server says 503)
    --river-rank N       keep rivers up to this Natural Earth rank (default 12)
    --selftest           build from the hand-made data with no downloads (for testing)

Credit to show in the app: Natural Earth; Terrain Tiles (Mapzen, Tilezen, SRTM and other sources);
Corine Land Cover 2018 (c) European Union, Copernicus Land Monitoring Service, EEA.
The result is illustrative and for finding woods, not for navigation.
"""
import argparse
import io
import json
import math
import os
import sys
import time
import urllib.parse
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
CACHE = os.path.join(HERE, 'cache')
OUT_DART = os.path.join(HERE, '..', '..', 'lib', 'map', 'map_real.dart')
OUT_PREVIEW = os.path.join(HERE, 'real_preview.png')

# A polite request header. Put your email in here.
USER_AGENT = 'UKFungiPrototype/0.1 (personal project; contact: you@example.com)'

# Must match lib/map/uk_map.dart.
COLS, ROWS, TILE = 44, 56, 8
W, H = COLS * TILE, ROWS * TILE
FINE = 2                      # detail cells per tile side
CELL = TILE // FINE           # map pixels per detail cell
FCOLS, FROWS = COLS * FINE, ROWS * FINE
K = 0.5807
S = COLS / (12.8 * K)

NE = 'https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/'
CLC_URLS = [
    'https://copernicus.discomap.eea.europa.eu/arcgis/rest/services/'
    'Corine/CLC2018_WM/MapServer/export',
    'https://image.discomap.eea.europa.eu/arcgis/rest/services/'
    'Corine/CLC2018_WM/MapServer/export',
]
TERRAIN_URL = 'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png'


def ll2px(lon, lat):
    return (lon + 10.8) * K * S * TILE, (59.2 - lat) * S * TILE


def px2ll(x, y):
    return x / (TILE * K * S) - 10.8, 59.2 - y / (TILE * S)


def log(*a):
    print(*a, flush=True)


# --------------------------------------------------------------------------- downloads

def download(url, name, optional=False, attempts=3, wait=2):
    """Download to the cache. `url` may be a list of addresses to try in turn.
    A busy server (503) is retried with a growing pause. Files already in the
    cache are reused, so running the script again carries on where it stopped."""
    os.makedirs(CACHE, exist_ok=True)
    path = os.path.join(CACHE, name)
    if os.path.exists(path) and os.path.getsize(path) > 0:
        return path
    log('  downloading', name)
    urls = url if isinstance(url, (list, tuple)) else [url]
    last = None
    for attempt in range(attempts):
        for u in urls:
            req = urllib.request.Request(u, headers={'User-Agent': USER_AGENT})
            try:
                with urllib.request.urlopen(req, timeout=180) as r, open(path + '.part', 'wb') as f:
                    while True:
                        chunk = r.read(1 << 16)
                        if not chunk:
                            break
                        f.write(chunk)
                os.replace(path + '.part', path)
                return path
            except Exception as e:  # noqa: BLE001
                last = e
        if attempt < attempts - 1:
            pause = wait * (2 ** attempt) + 1
            log(f'    {last} - waiting {pause} s and trying again')
            time.sleep(pause)
    if optional:
        log('  could not get', name, '-', last)
        return None
    raise SystemExit(f'Could not download {url}\n{last}')


def load_geojson(name, optional=False):
    path = download(NE + name, name, optional=optional)
    if not path:
        return []
    with open(path, 'r', encoding='utf-8') as f:
        return json.load(f).get('features', [])


def load_first(names):
    """Try several file names for the same layer, in order."""
    for name in names:
        feats = load_geojson(name, optional=True)
        if feats:
            return feats
    raise SystemExit('Could not download the Natural Earth land file. '
                     'Check your internet connection and try again.')


def prop(props, *names, default=None):
    for n in names:
        for key in (n, n.upper(), n.lower()):
            if key in props and props[key] is not None:
                return props[key]
    return default


# --------------------------------------------------------------------------- geometry

def polygons_of(geom):
    """Yield polygons as lists of rings (each ring a list of (lon, lat))."""
    if not geom:
        return
    t = geom.get('type')
    c = geom.get('coordinates')
    if t == 'Polygon':
        yield [[(p[0], p[1]) for p in ring] for ring in c]
    elif t == 'MultiPolygon':
        for poly in c:
            yield [[(p[0], p[1]) for p in ring] for ring in poly]


def lines_of(geom):
    if not geom:
        return
    t = geom.get('type')
    c = geom.get('coordinates')
    if t == 'LineString':
        yield [(p[0], p[1]) for p in c]
    elif t == 'MultiLineString':
        for line in c:
            yield [(p[0], p[1]) for p in line]


def near_map(ring, margin=1.0):
    lo = [p[0] for p in ring]
    la = [p[1] for p in ring]
    return (max(lo) > -10.8 - margin and min(lo) < 2.0 + margin
            and max(la) > 49.7 - margin and min(la) < 59.2 + margin)


def fill_rings(rings_ll, mask, value, only_where=None):
    """Even-odd scanline fill of one polygon (outer ring plus holes) into the mask."""
    rows = {}
    for ring in rings_ll:
        pts = [ll2px(lon, lat) for lon, lat in ring]
        n = len(pts)
        for i in range(n):
            x0, y0 = pts[i]
            x1, y1 = pts[(i + 1) % n]
            if y0 == y1:
                continue
            if y0 > y1:
                x0, y0, x1, y1 = x1, y1, x0, y0
            ya = max(0, int(math.ceil(y0 - 0.5)))
            yb = min(H - 1, int(math.ceil(y1 - 0.5)) - 1)
            slope = (x1 - x0) / (y1 - y0)
            for y in range(ya, yb + 1):
                rows.setdefault(y, []).append(x0 + (y + 0.5 - y0) * slope)
    for y, xs in rows.items():
        xs.sort()
        for i in range(0, len(xs) - 1, 2):
            a = max(0, int(math.ceil(xs[i] - 0.5)))
            b = min(W, int(math.ceil(xs[i + 1] - 0.5)))
            base = y * W
            if only_where is None:
                for x in range(a, b):
                    mask[base + x] = value
            else:
                for x in range(a, b):
                    if mask[base + x] == only_where:
                        mask[base + x] = value


def simplify(pts, tol):
    """Ramer-Douglas-Peucker on a list of (x, y)."""
    if len(pts) < 3:
        return pts
    keep = [False] * len(pts)
    keep[0] = keep[-1] = True
    stack = [(0, len(pts) - 1)]
    while stack:
        a, b = stack.pop()
        ax, ay = pts[a]
        bx, by = pts[b]
        dx, dy = bx - ax, by - ay
        norm = math.hypot(dx, dy) or 1e-9
        best, idx = 0.0, -1
        for i in range(a + 1, b):
            d = abs((pts[i][0] - ax) * dy - (pts[i][1] - ay) * dx) / norm
            if d > best:
                best, idx = d, i
        if best > tol and idx > 0:
            keep[idx] = True
            stack.append((a, idx))
            stack.append((idx, b))
    return [p for p, k in zip(pts, keep) if k]


# --------------------------------------------------------------------------- map layers

LAND_COUNTRIES = {'united kingdom', 'ireland', 'isle of man', 'guernsey', 'jersey'}


def build_land(countries, lakes):
    mask = bytearray(W * H)  # 0 sea, 1 land, 2 lake
    used = 0
    for f in countries:
        props = f.get('properties') or {}
        name = str(prop(props, 'ADMIN', 'NAME', 'name', default='')).lower()
        if name not in LAND_COUNTRIES:
            continue
        for poly in polygons_of(f.get('geometry')):
            if not near_map(poly[0]):
                continue
            fill_rings(poly, mask, 1)
            used += 1
    log(f'  land: {used} polygons')
    nl = 0
    for f in lakes:
        for poly in polygons_of(f.get('geometry')):
            if not near_map(poly[0], 0.2):
                continue
            fill_rings(poly, mask, 2, only_where=1)
            nl += 1
    log(f'  lakes: {nl} polygons')
    return mask


def build_rivers(features, mask, max_rank):
    out = []
    seen = {'features': len(features), 'ranks': {}, 'near': 0}
    for f in features:
        props = f.get('properties') or {}
        cls = str(prop(props, 'featurecla', default='')).lower()
        if 'lake centerline' in cls:
            continue
        rank = prop(props, 'scalerank', 'rank', default=5)
        try:
            rank = int(rank)
        except (TypeError, ValueError):
            rank = 5
        seen['ranks'][rank] = seen['ranks'].get(rank, 0) + 1
        if rank > max_rank:
            continue
        width = 2 if rank <= 6 else 1
        for line in lines_of(f.get('geometry')):
            if not near_map(line, 0.2):
                continue
            seen['near'] += 1
            pts = [ll2px(lon, lat) for lon, lat in line]
            pts = simplify(pts, 0.5)
            # keep only the parts on or beside land
            run = []
            for x, y in pts:
                xi, yi = int(x), int(y)
                ok = False
                if 0 <= xi < W and 0 <= yi < H:
                    for dx in (-2, 0, 2):
                        for dy in (-2, 0, 2):
                            xx, yy = xi + dx, yi + dy
                            if 0 <= xx < W and 0 <= yy < H and mask[yy * W + xx] != 0:
                                ok = True
                if ok:
                    run.append((int(round(x)), int(round(y))))
                else:
                    if len(run) >= 2:
                        out.append((width, run))
                    run = []
            if len(run) >= 2:
                out.append((width, run))
    log(f'  rivers: {len(out)} lines '
        f'(file had {seen["features"]} features, {seen["near"]} lines near the map, '
        f'ranks {dict(sorted(seen["ranks"].items()))})')
    return out


def snap_to_land(x, y, mask, radius=7):
    xi, yi = int(x), int(y)
    best, bd = None, 1e9
    for dy in range(-radius, radius + 1):
        for dx in range(-radius, radius + 1):
            xx, yy = xi + dx, yi + dy
            if not (1 <= xx < W - 1 and 1 <= yy < H - 1):
                continue
            if mask[yy * W + xx] != 1:
                continue
            land = sum(1 for ax in (-1, 0, 1) for ay in (-1, 0, 1)
                       if mask[(yy + ay) * W + xx + ax] == 1)
            if land < 6:
                continue
            d = dx * dx + dy * dy
            if d < bd:
                bd, best = d, (xx, yy)
    return best


def rank_for(pop):
    if pop >= 400000:
        return 1
    if pop >= 120000:
        return 2
    if pop >= 40000:
        return 3
    return 4


def build_places(features, mask, extra):
    places = []
    for f in features:
        props = f.get('properties') or {}
        country = str(prop(props, 'adm0name', 'ADM0NAME', default='')).lower()
        if country not in LAND_COUNTRIES:
            continue
        g = f.get('geometry') or {}
        if g.get('type') != 'Point':
            continue
        lon, lat = g['coordinates'][:2]
        if not (-10.8 <= lon <= 2.0 and 49.7 <= lat <= 59.2):
            continue
        name = prop(props, 'name', 'nameascii', default=None)
        if not name:
            continue
        try:
            pop = float(prop(props, 'pop_max', 'pop_min', default=0) or 0)
        except (TypeError, ValueError):
            pop = 0
        places.append([str(name), lon, lat, rank_for(pop), pop])
    have = {p[0].lower() for p in places}
    # Towns the dataset leaves out, from the hand-made list.
    for name, lon, lat, rank in extra:
        if name.lower() in have:
            continue
        places.append([name, lon, lat, rank, 0])
    out = []
    taken = set()
    places.sort(key=lambda p: (p[3], -p[4]))
    for name, lon, lat, rank, _pop in places:
        x, y = ll2px(lon, lat)
        s = snap_to_land(x, y, mask)
        if s is None:
            continue
        key = (s[0] // 6, s[1] // 6)
        if key in taken:
            continue
        taken.add(key)
        out.append((name, s[0], s[1], rank))
    log(f'  places: {len(out)}')
    return out


# --------------------------------------------------------------------------- habitats

# Corine Land Cover legend colours (standard CLC palette).
CLC = {
    111: (230, 0, 77), 112: (255, 0, 0), 121: (204, 77, 242), 122: (204, 0, 0),
    123: (230, 204, 204), 124: (230, 204, 230), 131: (166, 0, 204), 132: (166, 77, 0),
    133: (255, 77, 255), 141: (255, 166, 255), 142: (255, 230, 255),
    211: (255, 255, 168), 212: (255, 255, 0), 213: (230, 230, 0), 221: (230, 128, 0),
    222: (242, 166, 77), 223: (230, 166, 0), 231: (230, 230, 77), 241: (255, 230, 166),
    242: (255, 230, 77), 243: (230, 204, 77), 244: (242, 204, 166),
    311: (128, 255, 0), 312: (0, 166, 0), 313: (77, 255, 0),
    321: (204, 242, 77), 322: (166, 255, 128), 323: (166, 230, 77), 324: (166, 242, 0),
    331: (230, 230, 230), 332: (204, 204, 204), 333: (204, 255, 204), 334: (0, 0, 0),
    335: (166, 230, 204), 411: (166, 166, 255), 412: (77, 77, 255), 421: (204, 204, 255),
    422: (230, 230, 255), 423: (166, 166, 230), 511: (0, 204, 242), 512: (128, 242, 230),
    521: (0, 255, 166), 522: (166, 255, 230), 523: (230, 242, 255),
}


def clc_group(code):
    if code == 311:
        return 'broad'
    if code == 312:
        return 'conif'
    if code == 313:
        return 'mixed'
    if code == 324:
        return 'scrub'
    if code == 322:
        return 'heath'
    if code in (321, 323):
        return 'grass'
    if code in (332, 333, 334):
        return 'rock'
    if code == 331:
        return 'beach'
    if code == 412:
        return 'bog'
    if code in (411, 421, 422, 423):
        return 'wet'
    if code // 100 == 1:
        return 'urban'
    if code // 100 == 2:
        return 'farm'
    if code // 100 == 5:
        return 'water'
    return 'none'


GROUPS = ['broad', 'conif', 'mixed', 'scrub', 'heath', 'grass', 'rock', 'beach',
          'bog', 'wet', 'urban', 'farm', 'water', 'none']
G_IDX = {g: i for i, g in enumerate(GROUPS)}


def merc(lon, lat):
    r = 6378137.0
    return (r * math.radians(lon),
            r * math.log(math.tan(math.pi / 4 + math.radians(lat) / 2)))


LANDCOVER_COMPLETE = False


def build_landcover(res, tile_px):
    global LANDCOVER_COMPLETE
    """Sample CLC at 2x2 points per map pixel. Returns counts[cell][group] or None."""
    from PIL import Image  # noqa: WPS433
    x0, y0 = merc(-10.9, 49.6)
    x1, y1 = merc(2.1, 59.3)
    ntx = int(math.ceil((x1 - x0) / (res * tile_px)))
    nty = int(math.ceil((y1 - y0) / (res * tile_px)))
    log(f'  land cover: {ntx * nty} images at {res} m per pixel')
    # Sample points bucketed by tile.
    buckets = {}
    sub = 2
    for py in range(H):
        for px in range(W):
            cell = (py // CELL) * FCOLS + (px // CELL)
            for sy in range(sub):
                for sx in range(sub):
                    lon, lat = px2ll(px + (sx + 0.5) / sub, py + (sy + 0.5) / sub)
                    mx, my = merc(lon, lat)
                    ix = (mx - x0) / res
                    iy = (y1 - my) / res
                    tx, ty = int(ix // tile_px), int(iy // tile_px)
                    buckets.setdefault((tx, ty), []).append(
                        (cell, int(ix - tx * tile_px), int(iy - ty * tile_px)))
    counts = [[0] * len(GROUPS) for _ in range(FCOLS * FROWS)]
    cache = {}
    unknown = {}
    failed = 0
    fail_run = 0
    for (tx, ty), pts in sorted(buckets.items()):
        if not (0 <= tx < ntx and 0 <= ty < nty):
            continue
        bx0 = x0 + tx * tile_px * res
        by1 = y1 - ty * tile_px * res
        bbox = f'{bx0},{by1 - tile_px * res},{bx0 + tile_px * res},{by1}'
        q = urllib.parse.urlencode({
            'f': 'image', 'bbox': bbox, 'bboxSR': 3857, 'imageSR': 3857,
            'size': f'{tile_px},{tile_px}', 'format': 'png32', 'transparent': 'true',
            'layers': 'show:1', 'dpi': 96,
        })
        path = download([u + '?' + q for u in CLC_URLS],
                        f'clc_{res}_{tile_px}_{tx}_{ty}.png',
                        optional=True, attempts=5, wait=4)
        if not path:
            failed += 1
            fail_run += 1
            if fail_run >= 3:
                log('  the land cover server is not answering. Stopping here.')
                break
            continue
        fail_run = 0
        try:
            im = Image.open(path).convert('RGBA')
        except Exception as e:  # noqa: BLE001
            log('  land cover image unreadable:', e)
            os.remove(path)
            return None
        pix = im.load()
        for cell, ix, iy in pts:
            if not (0 <= ix < tile_px and 0 <= iy < tile_px):
                continue
            r, g, b, a = pix[ix, iy]
            if a < 128:
                gi = G_IDX['none']
            else:
                key = (r, g, b)
                gi = cache.get(key)
                if gi is None:
                    best, bd = None, 1e9
                    for code, c in CLC.items():
                        d = (r - c[0]) ** 2 + (g - c[1]) ** 2 + (b - c[2]) ** 2
                        if d < bd:
                            bd, best = d, code
                    if bd <= 30 * 30:
                        gi = G_IDX[clc_group(best)]
                    else:
                        gi = G_IDX['none']
                        unknown[key] = unknown.get(key, 0) + 1
                    cache[key] = gi
            counts[cell][gi] += 1
    if failed:
        log(f'  {failed} land cover image(s) could not be downloaded. The ones that '
            'worked are saved: run this script again later to fill the gaps. '
            'Until then those areas use the hand-made woods and moors.')
    LANDCOVER_COMPLETE = failed == 0
    known = sum(sum(c[:-1]) for c in counts)
    total = sum(sum(c) for c in counts)
    log(f'  land cover: {known} of {total} samples matched the legend')
    if total == 0 or known < total * 0.05:
        top = sorted(unknown.items(), key=lambda kv: -kv[1])[:8]
        log('  land cover looks wrong (colours not recognised). Top unknown colours:', top)
        return None
    return counts


def elevation_grid(zoom):
    """Returns (mean, max) elevation in metres per detail cell, or None."""
    from PIL import Image  # noqa: WPS433
    n = 2 ** zoom

    def tile_of(lon, lat):
        xt = (lon + 180.0) / 360.0 * n
        yt = (1.0 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2.0 * n
        return xt, yt

    xa, ya = tile_of(-10.9, 59.3)
    xb, yb = tile_of(2.1, 49.6)
    tiles = {}
    for ty in range(int(ya), int(yb) + 1):
        for tx in range(int(xa), int(xb) + 1):
            url = TERRAIN_URL.format(z=zoom, x=tx, y=ty)
            path = download(url, f'terrain_{zoom}_{tx}_{ty}.png', optional=True)
            if not path:
                return None
            im = Image.open(path).convert('RGB')
            tiles[(tx, ty)] = (im.load(), im.size[0])
    sums = [0.0] * (FCOLS * FROWS)
    cnt = [0] * (FCOLS * FROWS)
    mx = [-1e9] * (FCOLS * FROWS)
    for py in range(H):
        for px in range(W):
            lon, lat = px2ll(px + 0.5, py + 0.5)
            xt, yt = tile_of(lon, lat)
            t = tiles.get((int(xt), int(yt)))
            if not t:
                continue
            pix, size = t
            r, g, b = pix[min(size - 1, int((xt - int(xt)) * size)),
                          min(size - 1, int((yt - int(yt)) * size))]
            e = (r * 256 + g + b / 256.0) - 32768
            if e < 0:
                e = 0
            cell = (py // CELL) * FCOLS + (px // CELL)
            sums[cell] += e
            cnt[cell] += 1
            if e > mx[cell]:
                mx[cell] = e
    mean = [(s / c) if c else 0.0 for s, c in zip(sums, cnt)]
    mxx = [m if m > -1e8 else 0.0 for m in mx]
    return mean, mxx


def hand_zone_biome(fx, fy):
    """Fallback biome from the hand-made zones, when no land cover is available."""
    from mapdata import ZONES
    lon, lat = px2ll((fx + 0.5) * CELL, (fy + 0.5) * CELL)
    best, bd = None, 9.0
    for zlon, zlat, zr, zb in ZONES:
        d = math.hypot((lon - zlon) * 0.6, lat - zlat) / zr
        if d < 1 and d < bd:
            bd, best = d, zb
    return {'wood': 'w', 'pine': 'p', 'hills': 'h', 'mountain': 'm', 'heath': 'e'}.get(best, 'g')


def cell_land_counts(mask):
    out = [0] * (FCOLS * FROWS)
    for y in range(H):
        for x in range(W):
            if mask[y * W + x] != 0:
                out[(y // CELL) * FCOLS + (x // CELL)] += 1
    return out


def pick_biomes(mask, counts, elev):
    """One letter per detail cell: g grass, w wood, p pine, h hills, m mountain, e heath, t wet."""
    land = cell_land_counts(mask)
    mean, mx = elev if elev else (None, None)
    out = []
    stats = {}
    for fy in range(FROWS):
        for fx in range(FCOLS):
            i = fy * FCOLS + fx
            if land[i] < CELL * CELL // 2:
                out.append('.')
                continue
            c = counts[i] if counts else None
            tot = sum(c[:-1]) if c else 0  # ignore 'none'
            letter = 'g'
            if c and tot > 0:
                f = {g: c[G_IDX[g]] / tot for g in GROUPS}
                broad = f['broad'] + 0.5 * f['mixed'] + 0.5 * f['scrub']
                conif = f['conif'] + 0.5 * f['mixed']
                forest = broad + conif
                m_mean = mean[i] if mean else 0
                m_max = mx[i] if mx else 0
                if m_max >= 900 or m_mean >= 550 or f['rock'] >= 0.3:
                    letter = 'm'
                elif forest >= 0.28:
                    letter = 'w' if broad >= conif else 'p'
                elif f['heath'] + 0.7 * f['bog'] >= 0.3:
                    letter = 'e'
                elif f['wet'] + 0.5 * f['bog'] >= 0.2:
                    letter = 't'
                elif m_mean >= 250 or m_max >= 500:
                    letter = 'h'
            else:
                letter = hand_zone_biome(fx, fy)
                if mean and letter in ('m', 'h'):
                    letter = 'g'  # the real terrain decides, not the hand-drawn hills
                if mean:
                    if mx[i] >= 900 or mean[i] >= 550:
                        letter = 'm'
                    elif letter == 'g' and (mean[i] >= 250 or mx[i] >= 500):
                        letter = 'h'
            stats[letter] = stats.get(letter, 0) + 1
            out.append(letter)
    log('  habitat cells:', dict(sorted(stats.items())))
    return ''.join(out)


# --------------------------------------------------------------------------- output

def rle(mask):
    runs = []
    cur, n = mask[0], 0
    for v in mask:
        if v == cur:
            n += 1
        else:
            runs.append(n * 4 + cur)
            cur, n = v, 1
    runs.append(n * 4 + cur)
    return runs


def dart_str(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"


def write_dart(mask, biomes, rivers, places, path, land_cover=False):
    runs = rle(mask)
    o = []
    o.append('// GENERATED by tool/map/fetch_real_map.py. Do not edit by hand.')
    o.append('// Data: Natural Earth (public domain); Terrain Tiles on AWS (Mapzen, Tilezen, SRTM and others);')
    if land_cover:
        o.append('// Corine Land Cover 2018 (c) European Union, Copernicus Land Monitoring Service, EEA.')
    else:
        o.append('// Land cover not used in this build: woods and moors come from the hand-made zones.')
    o.append('// Illustrative and for finding woods. Never use it to navigate.\n')
    o.append('class RealPlace {')
    o.append('  const RealPlace(this.name, this.x, this.y, this.rank);')
    o.append('  final String name;')
    o.append('  final int x; // map pixels')
    o.append('  final int y;')
    o.append('  final int rank; // 1 big city .. 4 small town')
    o.append('}\n')
    o.append(f'const bool kHasRealMap = true;')
    o.append('/// True only when every Corine land cover image was downloaded and used.')
    o.append(f'const bool kRealLandCover = {"true" if land_cover else "false"};')
    o.append(f'const int kRealW = {W};')
    o.append(f'const int kRealH = {H};')
    o.append('/// Land mask, row by row, run-length coded: count * 4 + value (0 sea, 1 land, 2 lake).')
    o.append('const List<int> kRealRuns = [')
    line = '  '
    for r in runs:
        piece = f'{r}, '
        if len(line) + len(piece) > 100:
            o.append(line.rstrip())
            line = '  '
        line += piece
    o.append(line.rstrip())
    o.append('];\n')
    o.append('/// One letter per detail cell: g grass, w wood, p pine, h hills, m mountain, e heath, t wet, . sea.')
    o.append(f'const String kRealBiomes =')
    for i in range(0, len(biomes), 112):
        o.append(f"    '{biomes[i:i + 112]}'")
    o[-1] += ';\n'
    o.append('/// Rivers: width, then x, y pairs in map pixels.')
    o.append('const List<List<int>> kRealRivers = [')
    for width, pts in rivers:
        flat = ', '.join(f'{x}, {y}' for x, y in pts)
        o.append(f'  [{width}, {flat}],')
    o.append('];\n')
    o.append('const List<RealPlace> kRealPlaces = [')
    for name, x, y, rank in places:
        o.append(f'  RealPlace({dart_str(name)}, {x}, {y}, {rank}),')
    o.append('];')
    with open(path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(o) + '\n')
    log('  wrote', os.path.normpath(path), f'({len(runs)} runs)')


def write_preview(mask, biomes, rivers, places, path):
    try:
        from PIL import Image, ImageDraw
    except ImportError:
        return
    pal = {'g': (211, 211, 160), 'w': (110, 155, 87), 'p': (60, 120, 90), 'h': (201, 143, 90),
           'm': (140, 134, 156), 'e': (154, 111, 168), 't': (150, 190, 160)}
    im = Image.new('RGB', (W, H), (120, 168, 189))
    pix = im.load()
    for y in range(H):
        for x in range(W):
            v = mask[y * W + x]
            if v == 0:
                continue
            if v == 2:
                pix[x, y] = (168, 205, 216)
                continue
            b = biomes[(y // CELL) * FCOLS + (x // CELL)]
            pix[x, y] = pal.get(b, (211, 211, 160))
    d = ImageDraw.Draw(im)
    for width, pts in rivers:
        d.line(pts, fill=(168, 205, 216), width=width)
    for name, x, y, rank in places:
        d.rectangle((x - 1, y - 1, x + 1, y + 1), fill=(160, 70, 50))
    im.resize((W * 3, H * 3), Image.NEAREST).save(path)
    log('  preview:', os.path.normpath(path))


# --------------------------------------------------------------------------- main

def hand_extra_places():
    from mapdata import PLACES
    return [(n, lon, lat, rank) for n, lon, lat, rank, _k in PLACES]


def selftest_inputs():
    """Fake 'downloaded' data made from the hand-drawn outlines, to test the pipeline offline."""
    from mapdata import LAND_POLYS, RIVERS, LAKE_POLYS
    countries = []
    for poly, k in LAND_POLYS:
        countries.append({'properties': {'ADMIN': 'Ireland' if k == 1 else 'United Kingdom'},
                          'geometry': {'type': 'Polygon', 'coordinates': [[list(p) for p in poly]]}})
    lakes = [{'properties': {}, 'geometry': {'type': 'Polygon', 'coordinates': [[list(p) for p in poly]]}}
             for poly in LAKE_POLYS]
    rivers = [{'properties': {'scalerank': 5},
               'geometry': {'type': 'LineString', 'coordinates': [list(p) for p in line]}}
              for line in RIVERS]
    return countries, lakes, rivers, []


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--skip-landcover', action='store_true')
    ap.add_argument('--skip-elevation', action='store_true')
    ap.add_argument('--river-rank', type=int, default=12)
    ap.add_argument('--terrain-zoom', type=int, default=7)
    ap.add_argument('--clc-res', type=int, default=300, help='metres per pixel when sampling land cover')
    ap.add_argument('--clc-tile', type=int, default=2000,
                    help='size in pixels of each land cover image; smaller (e.g. 800) '
                         'is gentler on a busy server but needs more downloads')
    ap.add_argument('--selftest', action='store_true')
    ap.add_argument('--out', default=OUT_DART)
    args = ap.parse_args()

    if args.selftest:
        log('Self-test: using the hand-made outlines, no downloads.')
        countries, lakes, rivers_f, places_f = selftest_inputs()
        args.skip_landcover = args.skip_elevation = True
    else:
        try:
            import PIL  # noqa: F401
        except ImportError:
            raise SystemExit('This needs Pillow. Run:  pip install pillow')
        log('1/5 Coastline, lakes, rivers and towns (Natural Earth)')
        countries = load_first(['ne_10m_admin_0_countries.geojson',
                                'ne_10m_admin_0_map_units.geojson'])
        lakes = load_geojson('ne_10m_lakes.geojson', optional=True)
        lakes += load_geojson('ne_10m_lakes_europe.geojson', optional=True)
        rivers_f = load_geojson('ne_10m_rivers_europe.geojson', optional=True)
        if not rivers_f:
            rivers_f = load_geojson('ne_10m_rivers_lake_centerlines.geojson', optional=True)
        places_f = load_geojson('ne_10m_populated_places_simple.geojson', optional=True)

    log('2/5 Drawing the land')
    mask = build_land(countries, lakes)
    if not any(mask):
        raise SystemExit('No land was drawn. Is the countries file the right one?')
    log('3/5 Rivers and towns')
    rivers = build_rivers(rivers_f, mask, args.river_rank)
    if not args.selftest:
        # The Europe file only has small rivers. Add the main rivers too.
        for name in ('ne_10m_rivers_lake_centerlines_scale_rank.geojson',
                     'ne_10m_rivers_lake_centerlines.geojson'):
            more = load_geojson(name, optional=True)
            if more:
                log('  adding main rivers from', name)
                rivers += build_rivers(more, mask, 99)
        log(f'  rivers in total: {len(rivers)} lines')
    places = build_places(places_f, mask, hand_extra_places())

    counts = elev = None
    if not args.skip_elevation:
        log('4/5 Elevation (Terrain Tiles on AWS)')
        elev = elevation_grid(args.terrain_zoom)
        if elev is None:
            log('  elevation unavailable, carrying on without it')
    if not args.skip_landcover:
        log('4/5 Land cover (Corine 2018)')
        counts = build_landcover(args.clc_res, args.clc_tile)
        if counts is None:
            log('  land cover unavailable, using the hand-made woods and moors instead')
    log('5/5 Habitats and output')
    biomes = pick_biomes(mask, counts, elev)
    # Drop repeated river lines (the same river is in more than one file).
    seen_lines, unique = set(), []
    for width, pts in rivers:
        key = (width, tuple(pts))
        if key in seen_lines or len(set(pts)) < 2:
            continue
        seen_lines.add(key)
        unique.append((width, pts))
    if len(unique) != len(rivers):
        log(f'  rivers: dropped {len(rivers) - len(unique)} repeated lines, {len(unique)} left')
    rivers = unique
    write_dart(mask, biomes, rivers, places, args.out,
               land_cover=bool(counts) and LANDCOVER_COMPLETE)
    write_preview(mask, biomes, rivers, places, OUT_PREVIEW if not args.selftest else
                  os.path.join(HERE, 'selftest_preview.png'))
    log('Done. Stop the app and start it again: flutter run -d chrome')


if __name__ == '__main__':
    main()
