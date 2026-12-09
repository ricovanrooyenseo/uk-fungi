# UK Fungi (prototype)

ADHD-friendly UK fungi checklist and finding guide. Phase 2 prototype from the spec and plan.

**Status: written but not yet compiled or run.** It was produced in an environment without Flutter, so expect a few small fixes the first time you run it.

## Run it

1. Install Flutter (stable) and create the platform folders once, from this folder:
   `flutter create --project-name uk_fungi .`
   (this adds `android/`, `ios/` and so on, and leaves `lib/` and `pubspec.yaml` alone).
2. `flutter pub get`
3. `flutter run`

## Look and feel

A quiet naturalist field guide: warm paper, ink, deep green, one ochre accent. Photos lead; names are set in a serif.

- **Photos first.** Each species shows its photo when it has one. Until then it shows a muted illustration (`lib/art.dart`) on a soft tint, so nothing is blank.
- **Motion kept small:** a soft fade-in, pictures that grow into the detail page, a season bar that fades in month by month, a thin progress bar that only fills, and a tiny squeeze on Found it.
- **Animations switch:** the sparkle button in the top bar turns all of it off. It is also off if the phone asks for reduced motion.

## Intro, settings and credits

- **First launch** shows three short pages: welcome, *Know the dangerous ones* (the Deadly species with photos, tap one to open it) and how it works. It is saved as seen (`onboarded_v1`). **Settings and about** (the cog in the top bar) can show it again.
- **Settings and about** also holds Appearance (Auto / Light / Dark, remembered), the animations switch, the full *dangerous ones* list (Deadly, then Poisonous) and Credits.
- **Credits** lists every photo's photographer, licence and link (tap to copy the link) from `assets/species.json`, and the map data credits. If the accurate map is not built, it says the map is hand-drawn instead. Run `python tool/build_seed.py` first so photos are in the data.
- **High contrast** (in Settings and about) gives stronger text, borders and warning colours in both light and dark.
- **Today's three picks** change each day, follow the habitat you choose, and **Show different ones** reshuffles them. Species with no recorded season yet (now 164 of 363) are only used to top up, and are marked *Season not recorded yet*. Deadly and controlled-substance species are never suggested there.
- **Dark mode** uses a deep green-black with soft off-white ink. Hazard colours get lighter tones in dark so they stay readable. The pixel map keeps its daylight colours.

## Adding photos

Needs Python 3.9+ and internet, run on your own PC from this folder:

1. Open `tool/fetch_photos.py` and put your email in `USER_AGENT` (a polite request to iNaturalist).
2. `python tool/fetch_photos.py` gets 2 photos for each of the 20 detailed species. Add `--all` for every species, `--only amanita-muscaria` for one, `--allow-nc` to also accept non-commercial licences.
3. `python tool/build_seed.py` writes the photos and credits into `assets/species.json`.
4. Stop the app and start it again with `flutter run -d chrome`. Changed assets need a full restart, not a hot reload.

By default only CC0 and CC BY photos are used, which stay safe if the app is ever paid or has ads. The photographer, licence and link are saved for every photo in `assets/photos/credits.json` and shown on the species page.
Check the licences before release; this script does not do your legal checking for you.

## What is in it

- **Today:** up to three species in season this month, each with a photo and one Found it button.
- **Checklist:** all 363 species as a picture grid, progress ring, search, filters (In season, Not found yet, Beginner picks). Found species are in full colour with a tick, unfound ones are soft.
- **Species:** hazard badge, what to look for, 12-month season bar, habitat and trees, look-alike warning, Found it button. The 50 beginner picks and 40 other species (the dangerous ones and their look-alikes, plus the most recorded) have **quick notes** (one memorable line, a size / grows-on / smell strip, and **Spot it in 3** clues), written in `tool/data/make_quick_notes.py` and merged by `build_seed.py`. A **Read more** block links to Wikipedia, GBIF and iNaturalist, built from the scientific name (`lib/read_more.dart`, uses the `url_launcher` package). Only the 20 pilot species have full notes, and 179 more have a season worked out from GBIF month counts (`tool/data/gbif_months.json`, rule in `tool/build_seed.py`); the rest show name, group, hazard and a short note.
- **My finds:** timeline of finds, swipe to remove, Undo on everything. Each find can have a habitat and a map pin.
- **Map:** a hand-drawn pixel map of Great Britain and Ireland (original art, inspired by classic adventure-game overworlds). Tap "Place a pin", pick a find, tap land. Pins are joined by a trail in the order you found things. "Fog" hides the places you have not been. Illustrative only, not for navigation. Pinch to zoom: from about 2x the map switches to a finer layer (a rougher coast, islands, rivers and lakes, small trees, hills and mountains, houses for towns), and names fade in as you zoom (countries and seas first, then cities, towns, and named woods like the New Forest). Pins shrink as you zoom so they never cover the detail.
- **Achievements:** worked out from your finds list (nothing extra is saved, no streaks, none for dangerous species). A small toast slides in when you earn one.
- **Habitat ("Where are you?"):** pick one of 8 broad habitats on Today. The Checklist gets a "Matches here" chip and Today leans towards species that fit. It is a nudge, not a filter: Deadly and Poisonous species are never hidden. Habitat tags are draft.

Finds are stored on the device (shared_preferences). No account, no network.

## Design rules it follows

- No "edible" or "safe" badge anywhere. Hazard labels only: Deadly, Poisonous, Caution (upsets the stomach, toxic raw, or easily confused with a dangerous species) and Controlled substance. All draft.
- Logging a find is two taps (open species, Found it), or one from Today. Undo on every action.
- Nothing is lost or punished: no streaks, no counters that go down.
- Disclaimer line on Today and Species screens; copy says photograph, do not pick.

## Not in this prototype yet

A credits screen, GPS (the map uses tap-to-place for now), a zoomable regional map, date editing on a find, reminders, onboarding and the "Know the dangerous ones" card, sound and haptic toggles, high-contrast mode, drift/SQLite (planned for when the data outgrows a JSON file).

## Accurate map (optional, needs internet)

The map starts hand-drawn. To switch to real data, run once on your PC from this folder:

1. `pip install pillow`
2. `python tool/map/fetch_real_map.py` (first run downloads about 100 MB and takes several minutes; later runs use the cache in `tool/map/cache`).
3. Stop the app and start it again with `flutter run -d chrome`.

It uses Natural Earth (coastline, islands, rivers, lakes, towns), Terrain Tiles on AWS (elevation, for hills and mountains) and Corine Land Cover 2018 (woods, heath, wetland). It writes `lib/map/map_real.dart`, which the app uses automatically when it has data. If the land cover or elevation download fails, the script says so and carries on with what it has. `--skip-landcover`, `--skip-elevation` and `--selftest` are available. Credits to show in the app: Natural Earth; Terrain Tiles (Mapzen, Tilezen, SRTM and others); Corine Land Cover 2018 (c) European Union, Copernicus Land Monitoring Service, EEA.

With real data, selecting a pinned find offers "Add habitat: ..." as a guess from the land cover under the pin (each cell is about 9 km, so it is only a guide).

## Hand-drawn map data

The geography (coast outlines, islands, rivers, lakes, biome zones, town and wood names) is hand-made in `tool/map/mapdata.py`. After editing it, run these from this folder:

1. `python tool/map/gen4.py` snaps each town onto land and writes `places_snapped.json` (and preview PNGs in the current folder).
2. `python tool/map/emit_dart.py` rewrites `lib/map/map_data.dart`.

`lib/map/map_data.dart` is generated, so edit `mapdata.py` instead. Needs Python with Pillow for step 1. Outlines are illustrative, not survey data.

## Species data

`assets/species.json` is generated. To rebuild after editing the data:

`python3 tool/build_seed.py`

Inputs are in `tool/data/`:
- `uk_fungi_shortlist.csv`: the shortlist (export of the spreadsheet), including the draft "Habitats (draft)" column.
- `pilot_entries.txt`: the 20 detailed entries, `|`-separated. Months are written as `Aug, Sep`.

All names, hazard labels, seasons and look-alike notes are **draft and unreviewed**. Do not ship before an expert has checked the toxicity and look-alike data (Gate 3 in the plan).
