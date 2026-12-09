"""Writes tool/data/clues.json: the extra "What could this be?" clues.
Draft, unreviewed, from general knowledge. Needs a mycologist's check.

Four extra clues per species, merged into each species' traits by build_seed.py:

  size    how wide the cap (or fruiting body) is. Pick every band that could fit.
          S under 3 cm   M 3 to 8 cm   L 8 to 15 cm   X over 15 cm
  spore   colour of a spore print (cap-and-stem fungi only)
          W white or cream   P pink or salmon   N brown, rusty or olive
          D dark purple-brown or black
  change  colour change when scratched, bruised or cut
          N none   Y yellow   R red, pink or orange   B blue or green
          K browning or blackening
  smell   N little or none, or pleasantly mushroomy
          S sweet, fruity, aniseed, almond or coconut
          M mealy (flour, cucumber) or radish
          U unpleasant or chemical (gas, soap, rotten, rubber, fishy, spermatic)

Rules for the data, because these clues can be misjudged:
  * Where unsure, write "?" (or leave a field out). An unknown clue NEVER rules a
    species out in the app.
  * For dangerous species the values are deliberately generous (more bands, more
    smells) so a wrong clue is less likely to hide them.
  * Genus defaults come first, then per-species overrides.

Edit here, then run:
    python3 tool/data/make_clues.py && python3 tool/build_seed.py
"""
import csv
import json
from pathlib import Path

HERE = Path(__file__).parent

SIZE = set("SMLX")
SPORE = set("WPND")
CHANGE = set("NYRBK")
SMELL = set("NSMU")

# genus: (size, spore, change, smell). "?" = unknown.
GENUS = {
    "Mycena": ("S", "W", "N", "?"),
    "Atheniella": ("S", "W", "N", "?"),
    "Phloeomana": ("S", "W", "N", "?"),
    "Roridomyces": ("S", "W", "N", "?"),
    "Hygrocybe": ("SM", "W", "N", "?"),
    "Gliophorus": ("SM", "W", "N", "?"),
    "Cuphophyllus": ("SM", "W", "N", "?"),
    "Porpolomopsis": ("M", "W", "N", "?"),
    "Hygrophorus": ("M", "W", "N", "?"),
    "Russula": ("M", "W", "N", "?"),
    "Lactarius": ("M", "W", "N", "?"),
    "Lactifluus": ("ML", "W", "N", "?"),
    "Amanita": ("ML", "W", "N", "?"),
    "Agaricus": ("ML", "D", "?", "?"),
    "Boletus": ("ML", "N", "N", "?"),
    "Imleria": ("ML", "N", "?", "?"),
    "Xerocomellus": ("M", "N", "?", "?"),
    "Xerocomus": ("M", "N", "?", "?"),
    "Leccinum": ("ML", "N", "?", "?"),
    "Suillus": ("ML", "N", "N", "?"),
    "Chalciporus": ("M", "N", "N", "?"),
    "Caloboletus": ("ML", "N", "?", "?"),
    "Suillellus": ("ML", "N", "?", "?"),
    "Pseudoboletus": ("SM", "N", "N", "?"),
    "Tricholoma": ("M", "W", "N", "?"),
    "Inocybe": ("SM", "N", "N", "?"),
    "Pseudosperma": ("SM", "N", "N", "?"),
    "Cortinarius": ("SM", "N", "N", "?"),
    "Entoloma": ("SM", "P", "N", "?"),
    "Pluteus": ("M", "P", "N", "?"),
    "Volvopluteus": ("ML", "P", "N", "?"),
    "Clitopilus": ("M", "P", "N", "?"),
    "Rhodotus": ("M", "P", "N", "?"),
    "Macrocystidia": ("S", "P", "N", "?"),
    "Clitocybe": ("M", "W", "N", "?"),
    "Infundibulicybe": ("M", "W", "N", "?"),
    "Paralepista": ("M", "W", "N", "?"),
    "Pseudoclitocybe": ("M", "W", "N", "?"),
    "Lepista": ("ML", "P", "N", "?"),
    "Rugosomyces": ("SM", "W", "N", "?"),
    "Lepiota": ("S", "W", "N", "?"),
    "Macrolepiota": ("LX", "W", "N", "?"),
    "Chlorophyllum": ("LX", "W", "?", "?"),
    "Echinoderma": ("ML", "W", "N", "?"),
    "Coprinus": ("ML", "D", "N", "?"),
    "Coprinopsis": ("S", "D", "N", "?"),
    "Coprinellus": ("S", "D", "N", "?"),
    "Parasola": ("S", "D", "N", "?"),
    "Panaeolus": ("SM", "D", "N", "?"),
    "Psathyrella": ("SM", "D", "N", "?"),
    "Candolleomyces": ("M", "D", "N", "?"),
    "Lacrymaria": ("M", "D", "N", "?"),
    "Protostropharia": ("S", "D", "N", "?"),
    "Stropharia": ("M", "D", "?", "?"),
    "Hypholoma": ("SM", "D", "N", "?"),
    "Leratiomyces": ("M", "D", "N", "?"),
    "Psilocybe": ("S", "D", "B", "M"),
    "Pholiota": ("SM", "N", "N", "?"),
    "Kuehneromyces": ("SM", "N", "N", "?"),
    "Gymnopilus": ("M", "N", "N", "?"),
    "Galerina": ("S", "N", "N", "?"),
    "Conocybe": ("S", "N", "N", "?"),
    "Pholiotina": ("S", "N", "N", "?"),
    "Bolbitius": ("S", "N", "N", "?"),
    "Agrocybe": ("SM", "N", "N", "?"),
    "Crepidotus": ("S", "N", "N", "?"),
    "Tubaria": ("S", "N", "N", "?"),
    "Hebeloma": ("M", "N", "N", "?"),
    "Paxillus": ("ML", "N", "K", "?"),
    "Tapinella": ("ML", "N", "K", "?"),
    "Chroogomphus": ("M", "D", "?", "?"),
    "Laccaria": ("SM", "W", "N", "N"),
    "Marasmius": ("S", "W", "N", "?"),
    "Gymnopus": ("SM", "W", "N", "?"),
    "Collybiopsis": ("S", "W", "N", "?"),
    "Rhodocollybia": ("M", "W", "N", "?"),
    "Rhizomarasmius": ("S", "W", "N", "?"),
    "Baeospora": ("S", "W", "N", "?"),
    "Flammulina": ("SM", "W", "N", "?"),
    "Oudemansiella": ("M", "W", "N", "?"),
    "Hymenopellis": ("M", "W", "N", "?"),
    "Armillaria": ("ML", "W", "N", "?"),
    "Lyophyllum": ("ML", "W", "?", "?"),
    "Megacollybia": ("ML", "W", "N", "?"),
    "Pleurotus": ("ML", "W", "N", "?"),
    "Sarcomyxa": ("M", "W", "N", "?"),
    "Panellus": ("S", "W", "N", "?"),
    "Resupinatus": ("S", "W", "N", "?"),
    "Tricholomopsis": ("ML", "W", "N", "?"),
    "Rickenella": ("S", "W", "N", "?"),
    "Cystoderma": ("S", "W", "N", "?"),
    "Calocybe": ("ML", "W", "N", "?"),
    "Cantharellus": ("M", "W", "N", "?"),
    "Craterellus": ("M", "W", "N", "?"),
    "Hygrophoropsis": ("M", "W", "N", "N"),
    "Hydnum": ("ML", "W", "?", "N"),
}

# Defaults for the groups that are not cap and stem: size only.
GROUP_SIZE = {
    "Brackets and crusts": "M",
    "Other (crusts, spot and cinder fungi)": "S",
    "Clubs, corals and tooth fungi": "SM",
    "Puffballs, stinkhorns and earthstars": "SM",
    "Cup fungi and morels": "S",
    "Jelly fungi": "SM",
}

# species: field overrides, as "size|spore|change|smell" with "." = keep the default.
OVER = {
    # --- Deadly: generous on purpose
    "Amanita phalloides": "ML|.|N|NSU",
    "Amanita virosa": "ML|.|N|NSU",
    "Cortinarius rubellus": "SM|.|N|NM",
    "Cortinarius orellanus": "SM|.|N|NM",
    "Galerina marginata": "SM|.|N|NM",
    "Pholiotina rugosa": "SM|.|N|NM",
    "Inocybe erubescens": "ML|.|NR|NS",
    "Lepiota castanea": "S|.|N|NU",
    # --- Amanita
    "Amanita muscaria": "ML|.|N|N",
    "Amanita rubescens": "ML|.|R|N",
    "Amanita citrina": "ML|.|N|U",
    "Amanita fulva": "M|.|N|N",
    "Amanita excelsa": "ML|.|N|NM",
    "Amanita vaginata": "M|.|N|N",
    "Amanita pantherina": "ML|.|N|NM",
    # --- Agaricus
    "Agaricus campestris": "M|.|NR|N",
    "Agaricus arvensis": "LX|.|Y|S",
    "Agaricus xanthodermus": "ML|.|Y|U",
    "Agaricus sylvaticus": "ML|.|R|NS",
    "Agaricus sylvicola": "ML|.|Y|S",
    "Agaricus augustus": "LX|.|Y|S",
    # --- Boletes
    "Boletus edulis": "LX|.|N|N",
    "Imleria badia": "ML|.|B|N",
    "Xerocomellus chrysenteron": "M|.|NB|?",
    "Xerocomellus porosporus": "M|.|NB|?",
    "Xerocomellus pruinatus": "M|.|NB|?",
    "Xerocomus subtomentosus": "M|.|NB|?",
    "Suillellus luridus": "ML|.|B|?",
    "Caloboletus radicans": "ML|.|B|?",
    "Leccinum scabrum": "ML|.|NK|N",
    "Leccinum versipelle": "ML|.|K|N",
    "Pseudoboletus parasiticus": "S|.|N|?",
    "Chalciporus piperatus": "M|.|N|N",
    # --- Knights
    "Tricholoma saponaceum": "M|.|NRB|U",
    "Tricholoma sulphureum": "M|.|N|U",
    "Tricholoma pardinum": "ML|.|N|M",
    "Tricholoma terreum": "M|.|N|NM",
    "Tricholoma ustale": "M|.|NK|M",
    "Tricholoma scalpturatum": "M|.|NY|M",
    "Tricholoma fulvum": "M|.|N|M",
    "Calocybe gambosa": "ML|.|N|M",
    # --- Funnels and blewits
    "Clitocybe nebularis": "ML|.|N|SU",
    "Clitocybe fragrans": "SM|.|N|S",
    "Clitocybe odora": "M|.|N|S",
    "Clitocybe rivulosa": "SM|.|N|M",
    "Clitocybe dealbata": "SM|.|N|M",
    "Clitocybe vibecina": "S|.|N|M",
    "Infundibulicybe geotropa": "LX|.|N|NS",
    "Infundibulicybe gibba": "M|.|N|NS",
    "Paralepista flaccida": "M|.|N|N",
    "Lepista nuda": "ML|.|N|S",
    "Lepista personata": "ML|.|N|S",
    "Lepista sordida": "M|.|N|NS",
    "Macrocystidia cucumis": "S|.|N|MU",
    # --- Mycena
    "Mycena galericulata": "SM|.|N|M",
    "Mycena pura": "SM|.|N|M",
    "Mycena polygramma": "SM|.|N|N",
    "Mycena inclinata": "SM|.|N|U",
    "Mycena pelianthina": "SM|.|N|M",
    "Mycena haematopus": "S|.|R|N",
    "Mycena sanguinolenta": "S|.|R|N",
    "Mycena crocata": "S|.|R|N",
    "Mycena leptocephala": "S|.|N|U",
    "Mycena arcangeliana": "S|.|N|U",
    "Mycena filopes": "S|.|N|U",
    # --- Milkcaps
    "Lactarius glyciosmus": "SM|.|N|S",
    "Lactarius camphoratus": "SM|.|N|S",
    "Lactarius quietus": "M|.|N|U",
    "Lactarius deliciosus": "ML|.|B|NS",
    "Lactarius deterrimus": "ML|.|B|N",
    "Lactarius turpis": "ML|.|K|N",
    "Lactarius chrysorrheus": "M|.|Y|N",
    "Lactarius vietus": "M|.|K|N",
    "Lactarius tabidus": "SM|.|NY|N",
    "Lactarius pyrogalus": "M|.|NY|N",
    "Lactarius torminosus": "M|.|N|N",
    "Lactarius blennius": "M|.|N|N",
    "Lactarius rufus": "M|.|N|N",
    "Lactarius subdulcis": "SM|.|N|N",
    # --- Brittlegills
    "Russula foetens": "ML|.|N|U",
    "Russula fellea": "M|.|N|S",
    "Russula xerampelina": "ML|.|NK|U",
    "Russula sardonia": "M|.|N|S",
    "Russula emetica": "M|.|N|NS",
    "Russula densifolia": "ML|.|RK|N",
    "Russula adusta": "ML|.|K|N",
    "Russula delica": "ML|.|N|N",
    "Russula nobilis": "SM|.|N|?",
    "Russula nitida": "SM|.|N|?",
    "Russula fragilis": "SM|.|N|?",
    "Russula betularum": "SM|.|N|?",
    "Russula vesca": "M|.|N|N",
    "Russula cyanoxantha": "ML|.|N|N",
    "Russula ochroleuca": "M|.|N|N",
    # --- Fibrecaps, webcaps, pinkgills, shields
    "Inocybe geophylla": "S|.|N|U",
    "Inocybe lilacina": "S|.|N|U",
    "Inocybe asterospora": "SM|.|N|?",
    "Pseudosperma rimosum": "SM|.|N|U",
    "Cortinarius anomalus": "M|.|N|N",
    "Cortinarius hemitrichus": "SM|.|N|?",
    "Entoloma sinuatum": "ML|.|N|M",
    "Entoloma rhodopolium": "M|.|N|MU",
    "Entoloma conferendum": "S|.|N|M",
    "Entoloma sericeum": "SM|.|N|M",
    "Entoloma sericellum": "S|.|N|?",
    "Clitopilus prunulus": "M|.|N|M",
    "Pluteus cervinus": "ML|.|N|M",
    # --- Lepiotas and inkcaps
    "Lepiota cristata": "S|.|N|U",
    "Echinoderma asperum": "ML|.|N|U",
    "Macrolepiota procera": "LX|.|N|N",
    "Macrolepiota mastoidea": "ML|.|N|N",
    "Chlorophyllum rhacodes": "LX|.|R|N",
    "Coprinus comatus": "ML|.|N|N",
    "Coprinopsis atramentaria": "M|.|N|?",
    "Coprinopsis picacea": "M|.|N|?",
    "Psilocybe semilanceata": "S|.|B|M",
    "Psilocybe cyanescens": "SM|.|B|M",
    "Stropharia caerulea": "M|.|NB|?",
    "Stropharia aeruginosa": "M|.|N|?",
    "Hypholoma fasciculare": "SM|.|N|NU",
    "Hypholoma lateritium": "M|.|N|?",
    "Pholiota squarrosa": "ML|.|N|M",
    "Pholiota gummosa": "SM|.|N|?",
    "Hebeloma crustuliniforme": "M|.|N|M",
    "Hebeloma mesophaeum": "SM|.|N|M",
    "Gymnopilus penetrans": "M|.|N|?",
    # --- Others in cap and stem
    "Marasmius oreades": "SM|.|N|S",
    "Gymnopus fusipes": "ML|.|N|N",
    "Armillaria mellea": "ML|.|N|N",
    "Armillaria gallica": "M|.|N|N",
    "Pleurotus ostreatus": "ML|.|N|NS",
    "Flammulina velutipes": "SM|.|N|N",
    "Oudemansiella mucida": "M|.|N|N",
    "Cantharellus cibarius": "M|.|N|S",
    "Craterellus cornucopioides": "M|.|N|S",
    "Craterellus tubaeformis": "SM|.|N|NS",
    "Hygrophoropsis aurantiaca": "M|.|N|N",
    "Hydnum repandum": "ML|.|NY|N",
    "Hydnum rufescens": "M|.|N|N",
    "Hygrocybe conica": "SM|.|K|N",
    "Hygrocybe acutoconica": "SM|.|NK|?",
    "Hygrocybe punicea": "ML|.|N|?",
    "Hygrocybe coccinea": "SM|.|N|N",
    "Hygrocybe ceracea": "S|.|N|N",
    "Hygrocybe miniata": "S|.|N|?",
    "Hygrocybe glutinipes": "S|.|N|?",
    "Hygrocybe insipida": "S|.|N|?",
    "Hygrocybe intermedia": "M|.|N|?",
    "Hygrocybe splendidissima": "M|.|N|?",
    "Cuphophyllus russocoriaceus": "S|.|N|S",
    "Cuphophyllus pratensis": "M|.|N|N",
    "Cuphophyllus virgineus": "SM|.|N|N",
    "Hygrophorus hypothejus": "M|.|N|?",
    "Tapinella atrotomentosa": "ML|.|K|?",
    "Paxillus involutus": "ML|.|K|N",
    "Rhodocollybia butyracea": "M|.|N|N",
    "Gymnopus dryophilus": "SM|.|N|N",
    "Kuehneromyces mutabilis": "SM|.|N|?",
    # --- Non-cap groups: size, change, smell (spore is never asked for these)
    "Daedaleopsis confragosa": "ML|-|R|?",
    "Abortiporus biennis": "ML|-|R|?",
    "Cyanosporus caesius": "SM|-|B|?",
    "Fistulina hepatica": "ML|-|R|?",
    "Meripilus giganteus": "X|-|K|?",
    "Ganoderma applanatum": "LX|-|K|?",
    "Ganoderma adspersum": "LX|-|K|?",
    "Cerioporus squamosus": "LX|-|N|?",
    "Laetiporus sulphureus": "LX|-|N|?",
    "Fomitopsis betulina": "ML|-|N|?",
    "Fomes fomentarius": "LX|-|N|?",
    "Grifola frondosa": "LX|-|N|?",
    "Phaeolus schweinitzii": "LX|-|?|?",
    "Inonotus hispidus": "LX|-|?|?",
    "Pseudoinonotus dryadeus": "LX|-|?|?",
    "Trametes versicolor": "SM|-|N|?",
    "Trametes hirsuta": "SM|-|N|?",
    "Trametes gibbosa": "ML|-|N|?",
    "Trametes ochracea": "M|-|N|?",
    "Bjerkandera adusta": "SM|-|N|?",
    "Heterobasidion annosum": "ML|-|?|?",
    "Trichaptum abietinum": "S|-|N|?",
    "Polyporus leptocephalus": "M|-|N|?",
    "Polyporus tuberaster": "ML|-|N|?",
    "Picipes badius": "ML|-|N|?",
    "Mensularia radiata": "M|-|?|?",
    "Daedalea quercina": "ML|-|N|?",
    "Gloeophyllum sepiarium": "SM|-|N|?",
    "Phellinus pomaceus": "M|-|?|?",
    "Phellinus igniarius": "ML|-|?|?",
    "Amaropostia stiptica": "M|-|?|?",
    "Lentinus brumalis": "SM|-|N|?",
    "Schizophyllum commune": "S|-|N|?",
    "Plicatura crispa": "S|-|N|?",
    "Stereum hirsutum": "SM|-|N|?",
    "Stereum rugosum": "M|-|R|?",
    "Stereum gausapatum": "M|-|R|?",
    "Stereum sanguinolentum": "M|-|R|?",
    "Stereum subtomentosum": "M|-|Y|?",
    "Chondrostereum purpureum": "SM|-|N|?",
    "Thelephora terrestris": "M|-|N|?",
    "Terana coerulea": "M|-|N|?",
    "Phlebia radiata": "M|-|N|?",
    "Daldinia concentrica": "M|-|N|?",
    "Kretzschmaria deusta": "M|-|N|?",
    "Xylaria hypoxylon": "SM|-|N|?",
    "Xylaria polymorpha": "M|-|N|?",
    "Rhytisma acerinum": "S|-|N|?",
    "Hydnellum peckii": "M|-|R|?",
    "Sparassis crispa": "LX|-|N|?",
    "Hericium erinaceus": "LX|-|N|?",
    "Ramaria stricta": "ML|-|?|?",
    "Phallus impudicus": "LX|-|N|U",
    "Mutinus caninus": "ML|-|N|U",
    "Clathrus archeri": "M|-|N|U",
    "Calvatia gigantea": "X|-|N|N",
    "Bovistella utriformis": "ML|-|N|?",
    "Lycoperdon excipuliforme": "ML|-|N|?",
    "Lycoperdon perlatum": "SM|-|N|N",
    "Geastrum triplex": "M|-|N|?",
    "Scleroderma citrinum": "M|-|N|U",
    "Scleroderma areolatum": "M|-|N|U",
    "Morchella esculenta": "ML|-|N|N",
    "Helvella crispa": "ML|-|N|?",
    "Peziza badia": "M|-|N|?",
    "Aleuria aurantia": "SM|-|N|N",
    "Auricularia mesenterica": "ML|-|N|?",
    "Phaeotremella foliacea": "M|-|N|?",
}


def build():
    rows = list(csv.DictReader(open(HERE / "uk_fungi_shortlist.csv", encoding="utf-8")))
    out = {}
    for r in rows:
        sci, group = r["Scientific name"], r["Group"]
        genus = sci.split()[0]
        capstem = group == "Cap and stem"
        if capstem:
            if genus not in GENUS:
                size, spore, change, smell = "M", "?", "?", "?"
            else:
                size, spore, change, smell = GENUS[genus]
        else:
            size, spore, change, smell = GROUP_SIZE[group], "-", "?", "?"
        if sci in OVER:
            o_size, o_spore, o_change, o_smell = OVER[sci].split("|")
            size = size if o_size == "." else o_size
            spore = spore if o_spore == "." else o_spore
            change = change if o_change == "." else o_change
            smell = smell if o_smell == "." else o_smell
        assert set(size) <= SIZE, (sci, size)
        assert set(spore) <= SPORE | {"-", "?"}, (sci, spore)
        assert set(change) <= CHANGE | {"?"}, (sci, change)
        assert set(smell) <= SMELL | {"?"}, (sci, smell)
        if not capstem:
            assert spore == "-", sci

        def lst(v, allowed):
            return [c for c in v if c in allowed]

        out[sci] = {
            "size": lst(size, SIZE),
            "spore": lst(spore, SPORE),
            "change": lst(change, CHANGE),
            "smell": lst(smell, SMELL),
        }
    stray = sorted(set(OVER) - set(out))
    assert not stray, f"Overrides for species not in the shortlist: {stray}"
    return out


if __name__ == "__main__":
    clues = build()
    path = HERE / "clues.json"
    path.write_text(json.dumps(clues, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    known = lambda k: sum(1 for v in clues.values() if v[k])
    print(f"Wrote {len(clues)} species to {path}")
    print({k: known(k) for k in ("size", "spore", "change", "smell")})
