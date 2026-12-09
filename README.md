# Hollowcap (prototype)

Hollowcap is an ADHD-friendly UK fungi checklist and finding guide. Phase 2 prototype from the spec and plan.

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
- **What could this be?** (a card at the top of the Checklist tab): tap where you are, the shape, and this month, one question at a time with a progress bar (where, when, shape, then cap shape, colour of the top, what is underneath, gill colour and attachment, ring, sack or bulb at the base, what it grows on). Single-answer questions (where, when, shape, ring, base) move on by themselves after a tap; the others use Next. Every question can be skipped and a live count shows how many could fit, then the results page has tappable answer chips to change any answer. It narrows the draft list, dangerous species first. Several picks in one question mean "any of", species with unknown dates or clues are never ruled out, and **deadly species your clues ruled out are listed again in a collapsed box to double-check**. It never names a single answer (`lib/screens/identify_screen.dart`, no AI). The clues for all 363 species are in `tool/data/make_traits.py` (codes explained at the top), merged into `species.json` by `build_seed.py`. They are written from general knowledge and **need expert review**.
- **Extra clues (optional):** after the results, "Narrow it down with extra clues" asks four more questions: size (small to very large), colour change when scratched or cut, smell, and spore print colour (last, because it takes hours; its help sheet has a short how-to and says never to eat the cap). They are asked only on request so the main flow stays short. Data is in `tool/data/make_clues.py` (genus defaults plus per-species overrides, codes at the top), written to `clues.json` and merged into each species' traits by `build_seed.py`. An unknown clue (`?`) never rules a species out, and the values for deadly species are deliberately generous. Run `python3 tool/data/make_clues.py && python3 tool/build_seed.py` after editing. **Draft, needs expert review.**
- **Life list:** a "Life list: 23 of 363" strip at the top of Today and Awards opens a screen with the count, the next milestone (1, 10, 25, 50, 100, 250, then all), **your three for the month** (the same three all month so there is a small goal that can be finished; never deadly or controlled species), and progress by group with found / not yet filters (`lib/life_list.dart`, `lib/screens/life_list_screen.dart`). Worked out from your finds, so nothing is saved separately and nothing expires.
- **Tap-for-help:** every question in "What could this be?" has a **?** that opens a sheet explaining it in plain words, with simple line drawings for cap shapes, what is underneath, how gills meet the stem, rings, the base, size, colour change and the spore print (`lib/shroom_art.dart`, drawn in code, no image files; text in `lib/help_content.dart`). **Mushroom words** in Settings is a short plain-English glossary. All wording is draft and **needs expert review**.
- **Coming up** (calendar icon at the top of the Today tab): pick any month, opening on next month, to see what is **starting to appear** and what is **at its best**, with deadly and poisonous species listed first (`lib/screens/coming_up_screen.dart`, uses the existing season data).
- **If something goes wrong** (shield icon in the top bar, and Settings): an offline page with call buttons for 999 and NHS 111, what to do while waiting, children and dogs, and a short code of conduct (`lib/screens/safety_screen.dart`). The wording is from general knowledge and **needs clinician review**.
- **Easily confused** (compare icon at the top of the Today tab, Settings, and the "Often confused with" card on a species page): 13 look-alike pairs side by side with a "how to tell them apart" note. Pairs live in `lib/pairs.dart`; the notes are draft and **need expert review**.
- **Field comfort** (Settings): text size (Normal / Large / Larger, on top of the phone's own), Low glare, Easy reading (plainer, looser type) and Roomier buttons. Animations already turn off when the phone asks for reduced motion.
- **High contrast** (in Settings and about) gives stronger text, borders and warning colours in both light and dark.
- **Today's three picks** change each day, follow the habitat you choose, and **Show different ones** reshuffles them. Species with no recorded season yet (now 1 of 363, Tricholoma pardinum, which has too few UK records) are only used to top up, and are marked *Season not recorded yet*. Deadly and controlled-substance species are never suggested there.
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
- **Species:** hazard badge, what to look for, 12-month season bar, habitat and trees, look-alike warning, Found it button. The 50 beginner picks and 310 other species (every species except the two controlled-substance ones, which are left out on purpose) have **quick notes** (one memorable line, a size / grows-on / smell strip, and **Spot it in 3** clues), written in `tool/data/make_quick_notes.py` and merged by `build_seed.py`. A **Read more** block links to Wikipedia, GBIF and iNaturalist, built from the scientific name (`lib/read_more.dart`, uses the `url_launcher` package). Only the 20 pilot species have full notes, and 342 more have a season worked out from GBIF month counts (`tool/data/gbif_months.json`, rule in `tool/build_seed.py`; species with under 600 month-tagged records get a "rough guide" caption); the rest show name, group, hazard and a short note.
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

It uses Natural Earth (coastline, islands, rivers, lakes, towns), Terrain Tiles on AWS (elevation, for hills and mountains) and land cover (woods, heath, grass, wetland, farmland). Land cover comes from ESA WorldCover 2021 (10 m, CC BY 4.0, via the Terrascope WMS) by default; `--landcover corine` uses Corine Land Cover 2018 instead (its server has been refusing requests). WorldCover has one tree class, so pine woods come from the hand-made pine zones. Run `python tool/map/fetch_real_map.py --landcover-test` first to check the servers answer. It writes `lib/map/map_real.dart`, which the app uses automatically when it has data. If the land cover or elevation download fails, the script says so and carries on with what it has. `--skip-landcover`, `--skip-elevation`, `--clc-tile N` and `--selftest` are available. Credits to show in the app: Natural Earth; Terrain Tiles (Mapzen, Tilezen, SRTM and others); ESA WorldCover 2021 (c) ESA WorldCover project / Contains modified Copernicus Sentinel data (2021) processed by ESA WorldCover consortium.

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

## Name and logo

The app is called Hollowcap, with "UK fungi" as the small line under it. The mark is drawn in code (`lib/hollowcap_logo.dart`, all cubic Béziers on an 80 x 80 grid): an outline cap with tan gills, so it follows light, dark and high-contrast themes. `HollowcapMark` is the symbol alone (`inverted: true` gives the cream-on-green icon version), `HollowcapLockup` is the symbol plus wordmark. Run `python tool/apply_name.py` once to set the name in the web and phone platform files.

### Launcher icon

The phone icon is the mark in cream on the brand green (`assets/icon/`: `app_icon.png` full square, `app_icon_foreground.png` for Android adaptive icons, `app_icon_monochrome.png` for Android 13 themed icons). The gill band is drawn a little deeper than in the in-app logo so the tan still shows at icon size. To apply it to the platform folders run `dart run flutter_launcher_icons`. If Android or iOS folders are missing, run `flutter create --platforms=android,ios .` first.
