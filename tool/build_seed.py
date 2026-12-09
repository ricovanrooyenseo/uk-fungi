"""Build assets/species.json from the curated shortlist and pilot entries.

Run from the project root:  python3 tool/build_seed.py
Inputs (tool/data): uk_fungi_shortlist.csv, pilot_entries.txt
Output: assets/species.json
"""
import csv, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "tool" / "data"
MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]


def slug(name: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")


def months(text: str):
    out = []
    for part in text.split(","):
        part = part.strip()
        if not part:
            continue
        if part not in MONTHS:
            sys.exit(f"Unknown month '{part}' in '{text}'")
        out.append(MONTHS.index(part) + 1)
    return sorted(set(out))


pilot = {}
for n, line in enumerate((DATA / "pilot_entries.txt").read_text(encoding="utf-8").splitlines(), 1):
    if not line.strip():
        continue
    f = line.split("|")
    if len(f) != 12:
        sys.exit(f"pilot_entries.txt line {n}: expected 12 fields, got {len(f)}")
    common, sci, ben, haz, feat, look, mon, peak, hab, trees, freq, grp = f
    pilot[sci] = dict(features=feat, lookalikes=look, months=months(mon), peak=months(peak),
                      habitat=hab, trees=trees, frequency=freq)

# Seasons derived from GBIF UK records by month (tool/data/gbif_months.json).
# A month counts as "recorded" when it has at least 10% of the busiest month's records,
# and as "peak" at 55% or more. Hand-written pilot entries always win over these.
SEASON_MIN, PEAK_MIN = 0.10, 0.55
# Seasons built from fewer month-tagged UK records than this get a "rough guide" caption.
THIN_BELOW = 600
gbif_path = DATA / "gbif_months.json"
gbif_months = json.loads(gbif_path.read_text(encoding="utf-8")) if gbif_path.exists() else {}


def derive_season(counts):
    top = max(counts)
    if top <= 0:
        return [], []
    return ([i + 1 for i, c in enumerate(counts) if c >= SEASON_MIN * top],
            [i + 1 for i, c in enumerate(counts) if c >= PEAK_MIN * top])


# Short, scannable notes (spot it in 3, quick facts, fun hook), written in
# tool/data/make_quick_notes.py. Draft and unreviewed, like everything else.
quick_path = DATA / "quick_notes.json"
quick_notes = json.loads(quick_path.read_text(encoding="utf-8")) if quick_path.exists() else {}

# Look-and-feel traits (cap shape, colour, gills and so on) for "What could this
# be?", written in tool/data/make_traits.py. Draft and unreviewed.
traits_path = DATA / "traits.json"
traits = json.loads(traits_path.read_text(encoding="utf-8")) if traits_path.exists() else {}

# Extra clues (size, spore print, colour change, smell), from tool/data/make_clues.py.
clues_path = DATA / "clues.json"
clues = json.loads(clues_path.read_text(encoding="utf-8")) if clues_path.exists() else {}

credits_path = ROOT / "assets" / "photos" / "credits.json"
credits = json.loads(credits_path.read_text(encoding="utf-8")) if credits_path.exists() else {}

species, seen = [], set()
with open(DATA / "uk_fungi_shortlist.csv", newline="", encoding="utf-8") as fh:
    for row in csv.DictReader(fh):
        sci = row["Scientific name"]
        sid = slug(sci)
        if sid in seen:
            sys.exit(f"Duplicate id {sid}")
        seen.add(sid)
        entry = dict(
            id=sid, scientific=sci, common=row["Common name"], group=row["Group"],
            records=int(row["UK records (GBIF)"]) if row["UK records (GBIF)"] else 0,
            beginner=row["Beginner pick"] == "TRUE", hazard=row["Hazard (draft)"], note=row["Note"],
            status=row["Status"], features="", lookalikes="", months=[], peak=[], habitat="", trees="",
            frequency="", photos=credits.get(sid, []),
            habitats=[h.strip() for h in row.get("Habitats (draft)", "").split(";") if h.strip()],
        )
        if sci in pilot:
            entry.update(pilot.pop(sci))
        elif sci in gbif_months and len(gbif_months[sci]) == 12:
            entry["months"], entry["peak"] = derive_season(gbif_months[sci])
            if sum(gbif_months[sci]) < THIN_BELOW:
                entry["seasonThin"] = True
        if sci in quick_notes:
            entry.update(quick_notes.pop(sci))
        if sci in traits:
            entry["traits"] = traits.pop(sci)
        if sci in clues:
            entry.setdefault("traits", {}).update(clues.pop(sci))
        species.append(entry)

if clues:
    sys.exit(f"Clues for species missing from shortlist: {sorted(clues)}")

if traits:
    sys.exit(f"Traits for species missing from shortlist: {sorted(traits)}")

if quick_notes:
    sys.exit(f"Quick notes for species missing from shortlist: {sorted(quick_notes)}")

if pilot:
    sys.exit(f"Pilot species missing from shortlist: {sorted(pilot)}")

out = ROOT / "assets" / "species.json"
out.parent.mkdir(exist_ok=True)
out.write_text(json.dumps(species, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"Wrote {len(species)} species ({sum(1 for s in species if s['months'])} with a season, "
      f"{sum(1 for s in species if s['photos'])} with photos, {sum(1 for s in species if s.get('spot'))} with quick notes, "
      f"{sum(1 for s in species if s.get('seasonThin'))} with a thin season, "
      f"{sum(1 for s in species if s.get('traits'))} with traits, "
      f"{sum(1 for s in species if s.get('traits', {}).get('size'))} with extra clues) to {out}")
