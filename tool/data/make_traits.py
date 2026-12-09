"""Writes tool/data/traits.json (draft, unreviewed, from general knowledge).

One line per species:  Scientific name|cap|colour|under|gills|attach|ring|cup|on

Codes. Several letters mean "can be any of these", as shapes and colours change
with age, so it is better to list too many than too few. "-" means not
applicable (for example no gills on a bolete). "?" for ring or cup means unsure,
and an unsure value never rules a species out.

  cap     D domed  F flat  U funnel or dished  B bell or cone  M bump in the middle
  colour  W white or cream  Y yellow  O orange  R red or pink  N brown or tan
          G grey or black  X purple, blue or green
  under   G gills  P pores  S spines or teeth  V veins or ridges
  gills   W white or cream  Y yellow or orange  P pink or red  N brown or rusty
          D dark (purple, black, inky)
  attach  R run down the stem  J join the stem  F free of the stem
  ring    1 ring or ring zone on the stem  0 none
  cup     1 sack, cup or bulb at the stem base  0 none
  on      W wood  S soil or leaf litter  L grass  D dung or compost

Edit here, then run:  python3 tool/data/make_traits.py && python3 tool/build_seed.py
"""
import json
from pathlib import Path

T = {}

CAP = set("DFUBM")
COL = set("WYORNGX")
UNDER = set("GPSV")
GILL = set("WYPND")
ATT = set("RJF")
ON = set("WSLD")


def bulk(text):
    for raw in text.strip().splitlines():
        raw = raw.strip()
        if not raw or raw.startswith("#"):
            continue
        sci, cap, col, under, gills, att, ring, cup, on = raw.split("|")
        assert set(cap) <= CAP | {"-"}, raw
        assert set(col) <= COL | {"-"}, raw
        assert set(under) <= UNDER | {"-"}, raw
        assert set(gills) <= GILL | {"-"}, raw
        assert set(att) <= ATT | {"-"}, raw
        assert ring in "01?" and cup in "01?", raw
        assert set(on) <= ON | {"-"}, raw
        assert sci not in T, sci
        T[sci] = dict(
            cap=[] if cap == "-" else list(cap),
            col=[] if col == "-" else list(col),
            under=[] if under == "-" else list(under),
            gills=[] if gills == "-" else list(gills),
            attach=[] if att == "-" else list(att),
            ring=ring,
            cup=cup,
            on=[] if on == "-" else list(on),
        )


# Batch 1: cap and stem, first 125 by record count
bulk("""
Hypholoma fasciculare|DF|YO|G|YD|J|?|0|W
Amanita muscaria|DF|ROYW|G|W|F|1|1|S
Laccaria laccata|DFU|NO|G|PN|JR|0|0|S
Amanita rubescens|DF|NR|G|W|F|1|1|S
Russula ochroleuca|DF|Y|G|W|J|0|0|S
Cuphophyllus virgineus|DFU|W|G|W|R|0|0|L
Paxillus involutus|DFU|N|G|YN|R|0|0|S
Mycena galericulata|BDM|NG|G|WP|J|0|0|W
Coprinellus micaceus|DB|NO|G|WD|F|0|0|W
Coprinus comatus|B|W|G|WPD|F|1|0|LS
Clitocybe nebularis|DFU|G|G|W|R|0|0|S
Gliophorus psittacinus|DB|XYR|G|Y|J|0|0|L
Rhodocollybia butyracea|DF|N|G|W|FJ|0|0|S
Cuphophyllus pratensis|DFM|ON|G|YW|R|0|0|L
Pluteus cervinus|DF|NG|G|WP|F|0|0|W
Armillaria mellea|DF|YN|G|W|JR|1|0|W
Hygrocybe conica|B|ORY|G|Y|F|0|0|L
Laccaria amethystina|DFU|X|G|D|JR|0|0|S
Xerocomellus chrysenteron|D|N|P|-|-|0|0|S
Mycena galopus|B|GN|G|W|J|0|0|S
Gymnopus dryophilus|DF|NY|G|W|J|0|0|S
Leccinum scabrum|D|N|P|-|-|0|0|S
Lepista nuda|DF|XN|G|D|J|0|0|S
Hygrophoropsis aurantiaca|DFU|O|G|Y|R|0|0|S
Hygrocybe chlorophana|DF|Y|G|Y|J|0|0|L
Hygrocybe coccinea|DF|R|G|PY|J|0|0|L
Boletus edulis|D|N|P|-|-|0|0|S
Mycena pura|BD|XRN|G|WP|J|0|0|S
Imleria badia|D|N|P|-|-|0|0|S
Amanita citrina|DF|YW|G|W|F|1|1|S
Russula adusta|DFU|NG|G|W|JR|0|0|S
Lactarius quietus|DF|N|G|WN|JR|0|0|S
Tubaria furfuracea|DFU|N|G|N|JR|0|0|W
Russula cyanoxantha|DFU|XG|G|W|J|0|0|S
Collybiopsis peronata|DF|NY|G|YW|J|0|0|S
Cantharellus cibarius|DFU|YO|V|-|R|0|0|S
Amanita fulva|BDM|NO|G|W|F|0|1|S
Bolbitius titubans|BD|Y|G|N|F|0|0|LD
Flammulina velutipes|DF|ON|G|YW|J|0|0|W
Paralepista flaccida|DFU|ON|G|WY|R|0|0|S
Russula atropurpurea|DFU|XG|G|W|J|0|0|S
Pleurotus ostreatus|FU|GN|G|W|R|0|0|W
Oudemansiella mucida|DF|W|G|W|J|1|0|W
Gymnopilus penetrans|DF|ON|G|YN|J|?|0|W
Tricholomopsis rutilans|DF|YR|G|Y|J|0|0|W
Rickenella fibula|DU|O|G|WY|R|0|0|S
Lactarius tabidus|DFU|NO|G|WY|JR|0|0|S
Cystoderma amianthinum|DBM|YO|G|W|J|1|0|S
Lactarius turpis|DFU|NG|G|WY|R|0|0|S
Crepidotus variabilis|F|W|G|WN|J|0|0|W
Inocybe geophylla|BM|W|G|WN|J|0|0|S
Hygrocybe ceracea|DF|YO|G|Y|R|0|0|L
Coprinopsis atramentaria|DB|GN|G|WD|F|0|0|SW
Marasmius oreades|DM|NY|G|WY|F|0|0|L
Hymenopellis radicata|DFM|N|G|W|J|0|0|SW
Mycena vitilis|B|GN|G|W|J|0|0|S
Chlorophyllum rhacodes|DFM|NW|G|W|F|1|0|SL
Candolleomyces candolleanus|BDF|YNW|G|ND|J|0|0|S
Coprinellus disseminatus|D|WG|G|WD|J|0|0|W
Macrolepiota procera|DFM|NW|G|W|F|1|0|SL
Protostropharia semiglobata|D|Y|G|ND|J|1|0|D
Parasola plicatilis|BF|NG|G|D|F|0|0|L
Gymnopus confluens|DF|NW|G|W|F|0|0|S
Russula nobilis|DFU|R|G|W|J|0|0|S
Clitocybe fragrans|DFU|WNY|G|W|R|0|0|S
Hebeloma crustuliniforme|DF|NW|G|N|J|0|0|S
Entoloma conferendum|B|N|G|P|J|0|0|L
Lepiota cristata|DFM|NW|G|W|F|1|0|S
Lactarius blennius|DFU|NG|G|W|JR|0|0|S
Suillus grevillei|D|YO|P|-|-|1|0|S
Marasmius rotula|D|W|G|W|F|0|0|W
Rhodocollybia maculata|DF|WN|G|W|F|0|0|S
Mycena inclinata|BD|N|G|W|J|0|0|W
Kuehneromyces mutabilis|DM|NY|G|N|J|1|0|W
Mycena arcangeliana|BD|GN|G|W|J|0|0|W
Hygrocybe punicea|DB|R|G|Y|J|0|0|L
Mycena filopes|B|GN|G|W|J|0|0|S
Clitopilus prunulus|DFU|W|G|P|R|0|0|S
Lacrymaria lacrymabunda|DF|NY|G|D|J|1|0|SL
Lactarius subdulcis|DF|NR|G|W|J|0|0|S
Psathyrella piluliformis|D|N|G|ND|J|0|0|W
Pholiota squarrosa|DF|YN|G|YN|J|1|0|W
Collybiopsis ramealis|DF|NO|G|W|J|0|0|W
Hygrocybe reidii|DF|O|G|YW|R|0|0|L
Mycena leptocephala|B|GN|G|W|J|0|0|S
Hygrocybe insipida|DF|YO|G|Y|J|0|0|L
Agaricus campestris|DF|W|G|PD|F|1|0|L
Hygrocybe quieta|DF|NO|G|YW|R|0|0|L
Mycena epipterygia|B|YG|G|W|J|0|0|S
Russula fellea|DF|YN|G|WY|J|0|0|S
Russula betularum|DFU|RW|G|W|J|0|0|S
Panaeolus papilionaceus|BD|GWN|G|D|J|?|0|D
Crepidotus mollis|F|WN|G|N|J|0|0|W
Mycena haematopus|B|RN|G|WP|J|0|0|W
Gliophorus laetus|DF|NX|G|WP|R|0|0|L
Gliophorus irrigatus|DF|GN|G|W|R|0|0|L
Mycena polygramma|B|G|G|W|J|0|0|W
Calocybe gambosa|DF|W|G|W|J|0|0|LS
Infundibulicybe geotropa|DFU|WN|G|W|R|0|0|S
Lactarius glyciosmus|DFU|GN|G|W|JR|0|0|S
Tricholoma fulvum|DFM|NO|G|WY|J|0|0|S
Porpolomopsis calyptriformis|B|R|G|P|J|0|0|L
Russula fragilis|DFU|RX|G|W|J|0|0|S
Lactarius rufus|DFM|NR|G|WY|JR|0|0|S
Xerocomus subtomentosus|D|N|P|-|-|0|0|S
Suillus luteus|D|N|P|-|-|1|0|S
Phloeomana speirea|D|N|G|W|J|0|0|W
Gymnopus fusipes|DF|N|G|WN|J|0|0|WS
Crepidotus cesatii|F|W|G|WN|J|0|0|W
Chalciporus piperatus|D|NO|P|-|-|0|0|S
Clitocybe rivulosa|DF|WN|G|W|JR|0|0|L
Infundibulicybe gibba|U|NO|G|W|R|0|0|S
Megacollybia platyphylla|DF|GN|G|W|J|0|0|W
Mycena tenerrima|B|W|G|W|J|0|0|W
Psilocybe semilanceata|BM|NY|G|ND|J|0|0|L
Coprinopsis lagopus|B|GW|G|WD|F|0|0|S
Agaricus sylvaticus|DF|N|G|PD|F|1|0|S
Russula vesca|DFU|NR|G|W|J|0|0|S
Panellus stipticus|F|NY|G|YN|JR|0|0|W
Lactarius torminosus|DFU|RW|G|WP|R|0|0|S
Suillus bovinus|D|NY|P|-|-|0|0|S
Atheniella flavoalba|B|WY|G|W|J|0|0|S
Entoloma rhodopolium|DFM|GNW|G|P|J|0|0|S
Psathyrella corrugis|B|NG|G|ND|J|0|0|SL
Gymnopus androsaceus|D|N|G|W|F|0|0|S
""")

bulk("""
# Batch 2: cap and stem, rest
Pluteus salicinus|DFM|GX|G|WP|F|0|0|W
Amanita excelsa|DF|GN|G|W|F|1|1|S
Leccinum versipelle|D|O|P|-|-|0|0|S
Russula sardonia|DFU|XR|G|Y|J|0|0|S
Amanita phalloides|DF|XYW|G|W|F|1|1|S
Mycena sanguinolenta|B|RN|G|WP|J|0|0|S
Inocybe lilacina|BDM|XW|G|WN|J|0|0|S
Russula emetica|DFU|R|G|W|J|0|0|S
Cuphophyllus russocoriaceus|DF|W|G|W|R|0|0|L
Armillaria gallica|DF|NY|G|W|JR|1|0|W
Clitocybe odora|DF|XG|G|W|JR|0|0|S
Pseudosperma rimosum|BDM|YN|G|WN|J|0|0|S
Agaricus arvensis|DF|W|G|PD|F|1|0|L
Lactarius pyrogalus|DFU|GN|G|WY|R|0|0|S
Coprinopsis picacea|B|GW|G|WD|F|0|0|S
Russula claroflava|DF|Y|G|W|J|0|0|S
Agaricus xanthodermus|DF|WG|G|PD|F|1|0|SL
Volvopluteus gloiocephalus|DFM|WG|G|WP|F|0|1|SL
Lyophyllum decastes|DF|NG|G|W|J|0|0|SL
Stropharia aeruginosa|DF|XY|G|WD|J|1|0|S
Rickenella swartzii|DU|XN|G|W|R|0|0|S
Baeospora myosura|DF|N|G|W|J|0|0|S
Lactarius vietus|DFU|G|G|W|R|0|0|S
Amanita vaginata|BDF|GN|G|W|F|0|1|S
Tricholoma sulphureum|DFM|Y|G|Y|J|0|0|S
Lactarius deliciosus|DFU|O|G|Y|R|0|0|S
Mycena acicula|B|O|G|YW|J|0|0|S
Laccaria proxima|DF|NO|G|PN|JR|0|0|S
Tricholoma terreum|BDM|G|G|W|J|0|0|S
Mycena aetites|B|GN|G|W|J|0|0|L
Craterellus tubaeformis|U|NY|V|-|R|0|0|S
Hebeloma mesophaeum|DFM|N|G|N|J|1|0|S
Lactarius camphoratus|DFU|NR|G|WP|JR|0|0|S
Hygrocybe glutinipes|DF|OY|G|Y|JR|0|0|L
Galerina marginata|DBM|NY|G|YN|J|1|0|W
Lactarius pubescens|DFU|WR|G|WP|R|0|0|S
Clitocybe vibecina|DFU|GN|G|W|R|0|0|S
Lactarius deterrimus|DFU|O|G|Y|JR|0|0|S
Pholiota gummosa|DF|YX|G|YN|J|1|0|W
Russula xerampelina|DFU|RNX|G|WY|J|0|0|S
Hygrocybe miniata|DF|RO|G|Y|J|0|0|L
Entoloma sericellum|DF|W|G|P|J|0|0|L
Pleurotus cornucopiae|FU|WYN|G|W|R|0|0|W
Lactifluus vellereus|DFU|W|G|W|R|0|0|S
Xerocomellus pruinatus|D|NR|P|-|-|0|0|S
Cortinarius hemitrichus|BDM|NG|G|N|J|?|0|S
Rhodotus palmatus|DF|RO|G|P|J|0|0|W
Suillus variegatus|D|NY|P|-|-|0|0|S
Sarcomyxa serotina|F|XYN|G|Y|JR|0|0|W
Pseudoclitocybe cyathiformis|U|GN|G|WD|R|0|0|SW
Rugosomyces carneus|DFM|R|G|WP|J|0|0|L
Agaricus sylvicola|DF|WY|G|PD|F|1|0|S
Cortinarius anomalus|BDM|XN|G|ND|J|?|0|S
Stropharia caerulea|DF|XY|G|D|J|1|0|S
Entoloma sericeum|DF|NG|G|P|J|0|0|L
Tricholoma ustale|DFM|NR|G|WN|J|0|0|S
Russula delica|FU|W|G|W|R|0|0|S
Macrolepiota mastoidea|BDM|NW|G|W|F|1|0|SL
Agrocybe praecox|DF|NY|G|N|J|1|0|SLW
Psathyrella spadiceogrisea|DF|NG|G|ND|J|0|0|S
Russula foetens|DF|YN|G|W|J|0|0|S
Panaeolus semiovatus|BD|WYN|G|D|J|1|0|D
Hypholoma lateritium|DF|RN|G|WD|J|?|0|W
Echinoderma asperum|BDM|NR|G|W|F|1|0|S
Marasmius epiphyllus|D|W|G|W|J|0|0|S
Agaricus augustus|DF|N|G|PD|F|1|0|S
Chroogomphus rutilus|DFM|NOR|G|ND|R|?|0|S
Mycena pelianthina|BDM|XG|G|P|J|0|0|S
Inocybe asterospora|BM|N|G|N|J|0|0|S
Lepista personata|DF|NG|G|WP|J|0|0|L
Suillellus luridus|D|NO|P|-|-|0|0|S
Armillaria ostoyae|DF|N|G|W|JR|1|0|W
Tricholoma scalpturatum|DFM|GN|G|WY|J|0|0|S
Conocybe tenera|B|N|G|N|J|0|0|L
Russula caerulea|DM|XN|G|WY|J|0|0|S
Hygrophorus hypothejus|DFM|NO|G|Y|R|?|0|S
Tapinella atrotomentosa|DFU|N|G|YN|R|0|0|W
Tubaria conspersa|DFU|NO|G|N|JR|0|0|W
Gymnopus erythropus|DF|NR|G|WN|J|0|0|W
Xerocomellus porosporus|D|NG|P|-|-|0|0|S
Pleurotus dryinus|FU|WG|G|W|R|?|0|W
Russula nitida|DFU|XRN|G|W|J|0|0|S
Hygrocybe acutoconica|B|YOR|G|Y|J|0|0|L
Leratiomyces ceres|DF|RO|G|ND|J|1|0|WS
Macrocystidia cucumis|BD|NG|G|WP|J|0|0|S
Lactarius chrysorrheus|DFU|YO|G|WY|JR|0|0|S
Amanita pantherina|DF|NG|G|W|F|1|1|S
Lactarius aurantiacus|DFU|O|G|Y|JR|0|0|S
Hygrocybe intermedia|BD|OR|G|Y|J|0|0|L
Mycena crocata|B|YO|G|W|J|0|0|W
Russula rosea|DF|R|G|W|J|0|0|S
Suillus granulatus|D|NY|P|-|-|0|0|S
Agrocybe pediades|DF|YN|G|N|J|0|0|L
Mycena capillaris|B|WG|G|W|J|0|0|S
Russula heterophylla|DFU|X|G|W|J|0|0|S
Lactarius hepaticus|DFM|N|G|WY|J|0|0|S
Hypholoma capnoides|DF|YNO|G|WD|J|?|0|W
Russula densifolia|DFU|NG|G|W|J|0|0|S
Mycena stylobates|B|W|G|W|J|0|0|WS
Caloboletus radicans|D|GW|P|-|-|0|0|S
Lepiota castanea|BDM|N|G|W|F|?|0|S
Rhizomarasmius setosus|D|N|G|WN|J|0|0|S
Pseudoboletus parasiticus|D|NO|P|-|-|0|0|S
Coprinellus domesticus|DB|NO|G|WD|F|0|0|W
Lepista sordida|DF|XN|G|D|J|0|0|SL
Russula velenovskyi|DF|RN|G|WY|J|0|0|S
Hygrocybe splendidissima|DF|R|G|Y|J|0|0|L
Resupinatus applicatus|F|G|G|D|J|0|0|W
Craterellus cornucopioides|U|GN|V|-|R|0|0|S
Tricholoma saponaceum|DFM|GNX|G|W|J|0|0|S
Roridomyces roridus|B|WN|G|W|J|0|0|W
Coprinopsis nivea|B|W|G|WD|F|0|0|D
Amanita virosa|BDF|W|G|W|F|1|1|S
Psilocybe cyanescens|DFM|NY|G|ND|J|1|0|W
Cortinarius rubellus|BDM|NO|G|N|J|?|0|S
Pholiotina rugosa|B|NY|G|N|J|1|0|LS
Cortinarius orellanus|DFM|ON|G|N|J|?|0|S
Clitocybe dealbata|DFU|W|G|W|JR|0|0|L
Entoloma sinuatum|DFM|GNW|G|YP|J|0|0|S
Inocybe erubescens|BDM|WRN|G|WN|J|0|0|S
Tricholoma pardinum|DFM|G|G|W|J|0|0|S
""")

bulk("""
# Batch 3: brackets and crusts (under, colour, grows on only)
Trametes versicolor|-|NGXW|P|-|-|0|0|W
Fomitopsis betulina|-|NW|P|-|-|0|0|W
Daedaleopsis confragosa|-|N|PV|-|-|0|0|W
Cerioporus squamosus|-|YN|P|-|-|0|0|W
Bjerkandera adusta|-|GN|P|-|-|0|0|W
Laetiporus sulphureus|-|YO|P|-|-|0|0|W
Ganoderma adspersum|-|N|P|-|-|0|0|W
Fistulina hepatica|-|R|P|-|-|0|0|W
Meripilus giganteus|-|N|P|-|-|0|0|WS
Trametes gibbosa|-|W|PV|-|-|0|0|W
Heterobasidion annosum|-|N|P|-|-|0|0|W
Fomes fomentarius|-|GN|P|-|-|0|0|W
Polyporus leptocephalus|-|N|P|-|-|0|0|W
Ganoderma applanatum|-|NG|P|-|-|0|0|W
Trichaptum abietinum|-|GX|PS|-|-|0|0|W
Phaeolus schweinitzii|-|NY|P|-|-|0|0|WS
Cyanosporus caesius|-|WGX|P|-|-|0|0|W
Inonotus hispidus|-|NO|P|-|-|0|0|W
Amaropostia stiptica|-|W|P|-|-|0|0|W
Picipes badius|-|N|P|-|-|0|0|W
Mensularia radiata|-|N|P|-|-|0|0|W
Daedalea quercina|-|N|V|-|-|0|0|W
Schizophyllum commune|-|GW|G|W|-|0|0|W
Plicatura crispa|-|NO|G|W|-|0|0|W
Lentinus brumalis|-|N|P|-|-|0|0|W
Grifola frondosa|-|GN|P|-|-|0|0|WS
Abortiporus biennis|-|WRN|P|-|-|0|0|SW
Trametes hirsuta|-|GW|P|-|-|0|0|W
Polyporus tuberaster|-|N|P|-|-|0|0|SW
Gloeophyllum sepiarium|-|N|V|-|-|0|0|W
Pseudoinonotus dryadeus|-|NY|P|-|-|0|0|WS
Phellinus pomaceus|-|GN|P|-|-|0|0|W
Phellinus igniarius|-|GN|P|-|-|0|0|W
Trametes ochracea|-|NYW|P|-|-|0|0|W
# Batch 4: crusts, spot and cinder fungi
Xylaria hypoxylon|-|GW|-|-|-|0|0|W
Stereum hirsutum|-|YNG|V|-|-|0|0|W
Rhytisma acerinum|-|G|-|-|-|0|0|S
Daldinia concentrica|-|G|-|-|-|0|0|W
Nectria cinnabarina|-|RO|-|-|-|0|0|W
Stereum rugosum|-|N|V|-|-|0|0|W
Schizopora paradoxa|-|WY|P|-|-|0|0|W
Hypoxylon fragiforme|-|RN|-|-|-|0|0|W
Hypoxylon fuscum|-|NG|-|-|-|0|0|W
Jackrogersella multiformis|-|NG|-|-|-|0|0|W
Chondrostereum purpureum|-|XG|V|-|-|0|0|W
Diatrype stigma|-|G|-|-|-|0|0|W
Xylaria polymorpha|-|G|-|-|-|0|0|W
Byssomerulius corium|-|W|V|-|-|0|0|W
Xylodon sambuci|-|W|S|-|-|0|0|W
Phlebia radiata|-|OR|V|-|-|0|0|W
Stereum gausapatum|-|N|V|-|-|0|0|W
Kretzschmaria deusta|-|G|-|-|-|0|0|W
Hymenochaete rubiginosa|-|N|V|-|-|0|0|W
Stereum sanguinolentum|-|N|V|-|-|0|0|W
Stereum subtomentosum|-|YN|V|-|-|0|0|W
Coniophora puteana|-|N|V|-|-|0|0|W
Thelephora terrestris|-|N|V|-|-|0|0|S
Terana coerulea|-|X|V|-|-|0|0|W
# Batch 5: clubs, corals and tooth fungi
Calocera viscosa|-|YO|-|-|-|0|0|W
Clavulinopsis helvola|-|Y|-|-|-|0|0|L
Calocera cornea|-|YO|-|-|-|0|0|W
Clavulinopsis corniculata|-|Y|-|-|-|0|0|L
Clavulina coralloides|-|W|-|-|-|0|0|S
Hydnum repandum|-|ON|S|-|-|0|0|S
Clavulina rugosa|-|W|-|-|-|0|0|S
Clavulina cinerea|-|G|-|-|-|0|0|S
Clavaria fragilis|-|W|-|-|-|0|0|L
Clavulinopsis fusiformis|-|Y|-|-|-|0|0|L
Clavulinopsis luteoalba|-|YO|-|-|-|0|0|L
Sparassis crispa|-|WY|-|-|-|0|0|WS
Hydnellum peckii|-|WRN|S|-|-|0|0|S
Ramaria stricta|-|NO|-|-|-|0|0|W
Clavaria fumosa|-|G|-|-|-|0|0|L
Auriscalpium vulgare|-|N|S|-|-|0|0|S
Clavulinopsis laeticolor|-|YO|-|-|-|0|0|L
Hydnum rufescens|-|ON|S|-|-|0|0|S
Hericium erinaceus|-|W|S|-|-|0|0|W
Cordyceps militaris|-|OR|-|-|-|0|0|S
# Batch 6: puffballs, stinkhorns and earthstars
Scleroderma citrinum|-|YN|-|-|-|0|0|S
Lycoperdon perlatum|-|WN|-|-|-|0|0|S
Apioperdon pyriforme|-|WN|-|-|-|0|0|W
Phallus impudicus|-|WG|-|-|-|0|0|SW
Lycoperdon nigrescens|-|NG|-|-|-|0|0|S
Geastrum triplex|-|NW|-|-|-|0|0|S
Lycoperdon excipuliforme|-|WN|-|-|-|0|0|SL
Lycoperdon pratense|-|WN|-|-|-|0|0|L
Mutinus caninus|-|RO|-|-|-|0|0|SW
Calvatia gigantea|-|W|-|-|-|0|0|L
Bovista plumbea|-|WG|-|-|-|0|0|L
Scleroderma areolatum|-|YN|-|-|-|0|0|S
Bovista nigrescens|-|WN|-|-|-|0|0|L
Bovistella utriformis|-|WN|-|-|-|0|0|L
Cyathus striatus|-|N|-|-|-|0|0|W
Lycoperdon lividum|-|WN|-|-|-|0|0|L
Crucibulum laeve|-|YN|-|-|-|0|0|W
Geastrum fimbriatum|-|NW|-|-|-|0|0|S
Clathrus archeri|-|RW|-|-|-|0|0|SW
# Batch 7: cup fungi and morels
Ascocoryne sarcoides|-|XR|-|-|-|0|0|W
Chlorociboria aeruginascens|-|X|-|-|-|0|0|W
Aleuria aurantia|-|O|-|-|-|0|0|S
Scutellinia scutellata|-|R|-|-|-|0|0|WS
Peziza badia|-|N|-|-|-|0|0|S
Morchella esculenta|-|YN|-|-|-|0|0|S
Bisporella citrina|-|Y|-|-|-|0|0|W
Bulgaria inquinans|-|G|-|-|-|0|0|W
Helvella crispa|-|WY|-|-|-|0|0|S
Leotia lubrica|-|YO|-|-|-|0|0|S
Sarcoscypha austriaca|-|R|-|-|-|0|0|W
# Batch 8: jelly fungi
Auricularia auricula-judae|-|N|-|-|-|0|0|W
Tremella mesenterica|-|Y|-|-|-|0|0|W
Dacrymyces stillatus|-|YO|-|-|-|0|0|W
Exidia glandulosa|-|G|-|-|-|0|0|W
Exidia nucleata|-|W|-|-|-|0|0|W
Exidia thuretiana|-|W|-|-|-|0|0|W
Auricularia mesenterica|-|GN|-|-|-|0|0|W
Phaeotremella foliacea|-|N|-|-|-|0|0|W
Exidia recisa|-|NY|-|-|-|0|0|W
""")

if __name__ == "__main__":
    out = Path(__file__).with_name("traits.json")
    out.write_text(json.dumps(T, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Wrote {len(T)} species to {out}")
