"""Download licensed photos from iNaturalist for the species in assets/species.json.

Run this on your own PC (it needs internet). Python 3.9+, no extra packages.

    python tool/fetch_photos.py                  # the 20 pilot species, 2 photos each
    python tool/fetch_photos.py --all            # all species (slow, big)
    python tool/fetch_photos.py --only amanita-muscaria,phallus-impudicus
    python tool/fetch_photos.py --allow-nc       # also accept CC BY-NC (free app only)

What it does
- Asks iNaturalist for research-grade observations of each species, most-liked first.
- Keeps only photos whose licence is on the allowed list (default: CC0 and CC BY, which
  stay safe even if the app ever charges or shows ads).
- Saves each photo to assets/photos/<species-id>-<n>.jpg
- Writes assets/photos/credits.json with the photographer, licence and link for every photo.

Afterwards run  python tool/build_seed.py  to put the photos into assets/species.json.

Be polite to the service: the script pauses between requests. Please do not remove that.
Check each licence yourself before release: the licence belongs to the photo, not to this script.
"""
import argparse
import json
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPECIES_JSON = ROOT / "assets" / "species.json"
PHOTO_DIR = ROOT / "assets" / "photos"
CREDITS = PHOTO_DIR / "credits.json"
API = "https://api.inaturalist.org/v1/observations"
USER_AGENT = "uk-fungi-prototype/0.1 (personal project; contact: set-your-email@example.com)"
PAUSE = 1.2  # seconds between requests


def get_json(url: str):
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


def download(url: str, dest: Path) -> bool:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            dest.write_bytes(r.read())
        return True
    except (urllib.error.URLError, TimeoutError) as e:
        print(f"    download failed: {e}")
        return False


def find_photos(scientific: str, allowed: set, want: int, size: str):
    """Return up to `want` dicts: photo_id, url, licence, credit, source."""
    params = {
        "taxon_name": scientific,
        "photos": "true",
        "quality_grade": "research",
        "photo_license": ",".join(sorted(allowed)),
        "order_by": "votes",
        "order": "desc",
        "per_page": "30",
        "locale": "en",
    }
    data = get_json(API + "?" + urllib.parse.urlencode(params))
    found, seen = [], set()
    for obs in data.get("results", []):
        for p in obs.get("photos", []):
            lic = (p.get("license_code") or "").lower()
            pid = p.get("id")
            url = p.get("url") or ""
            if lic not in allowed or pid in seen or not url:
                continue
            seen.add(pid)
            found.append({
                "photo_id": pid,
                "url": url.replace("square", size),
                "licence": lic.upper().replace("-", " "),
                "credit": p.get("attribution") or "",
                "source": obs.get("uri") or "",
            })
            break  # one photo per observation, for variety
        if len(found) >= want:
            break
    return found


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--all", action="store_true", help="every species, not just the pilot 20")
    ap.add_argument("--only", help="comma-separated species ids")
    ap.add_argument("--per-species", type=int, default=2)
    ap.add_argument("--allow-nc", action="store_true", help="also accept CC BY-NC (non-commercial)")
    ap.add_argument("--size", default="medium", choices=["small", "medium", "large"])
    args = ap.parse_args()

    if not SPECIES_JSON.exists():
        sys.exit("assets/species.json not found. Run tool/build_seed.py first.")
    species = json.loads(SPECIES_JSON.read_text(encoding="utf-8"))

    if args.only:
        wanted = {s.strip() for s in args.only.split(",")}
        todo = [s for s in species if s["id"] in wanted]
    elif args.all:
        todo = species
    else:
        todo = [s for s in species if s["months"]]  # the detailed pilot entries
    if not todo:
        sys.exit("No species matched.")

    allowed = {"cc0", "cc-by"} | ({"cc-by-nc"} if args.allow_nc else set())
    PHOTO_DIR.mkdir(parents=True, exist_ok=True)
    credits = json.loads(CREDITS.read_text(encoding="utf-8")) if CREDITS.exists() else {}

    print(f"{len(todo)} species, licences allowed: {', '.join(sorted(allowed))}")
    for n, s in enumerate(todo, 1):
        sid = s["id"]
        have = [c for c in credits.get(sid, []) if (ROOT / c["file"]).exists()]
        if len(have) >= args.per_species:
            print(f"[{n}/{len(todo)}] {s['common']}: already has {len(have)}, skipping")
            continue
        print(f"[{n}/{len(todo)}] {s['common']} ({s['scientific']})")
        try:
            photos = find_photos(s["scientific"], allowed, args.per_species, args.size)
        except Exception as e:  # network or API trouble: say so and carry on
            print(f"    lookup failed: {e}")
            time.sleep(PAUSE * 2)
            continue
        time.sleep(PAUSE)
        saved = []
        for i, ph in enumerate(photos, 1):
            rel = f"assets/photos/{sid}-{i}.jpg"
            if download(ph["url"], ROOT / rel):
                saved.append({
                    "file": rel,
                    "credit": ph["credit"],
                    "licence": ph["licence"],
                    "source": ph["source"],
                })
            time.sleep(PAUSE)
        if saved:
            credits[sid] = saved
            print(f"    saved {len(saved)} photo(s)")
        else:
            print("    no allowed photos found (try --allow-nc, or add one by hand)")
        CREDITS.write_text(json.dumps(credits, ensure_ascii=False, indent=1), encoding="utf-8")

    print(f"Done. Credits written to {CREDITS}. Now run: python tool/build_seed.py")


if __name__ == "__main__":
    main()
