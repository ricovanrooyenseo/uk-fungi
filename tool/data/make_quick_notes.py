"""Writes tool/data/quick_notes.json (draft, unreviewed).

Each entry: spot = three short clues, facts = [label, value] pairs, hook = one memorable line.
Edit here, then run:  python3 tool/data/make_quick_notes.py && python3 tool/build_seed.py
"""
import json
from pathlib import Path

N = {}


def add(sci, spot, size, grows, hook, smell=None):
    assert len(spot) == 3, sci
    facts = [["Size", size], ["Grows on", grows]]
    if smell:
        facts.append(["Smell", smell])
    N[sci] = dict(spot=spot, facts=facts, hook=hook)


add("Trametes versicolor",
    ["Thin, wavy, fan-shaped brackets", "Colour rings across each fan", "Tiny pores underneath, no gills"],
    "Fans 3 to 8 cm across", "Dead hardwood logs and stumps, in layers",
    "No two are the same colour, but every one looks like a tiny turkey's tail.")
add("Hypholoma fasciculare",
    ["Grows in dense clumps on wood", "Sulphur-yellow cap, orange-brown in the middle", "Gills go from yellow to olive"],
    "Cap 2 to 7 cm", "Dead wood, stumps and buried roots",
    "It fruits in almost every month of the year, even in winter.")
add("Xylaria hypoxylon",
    ["Black, antler-like branching sticks", "White powdery tips when young", "Tough and woody, not soft"],
    "3 to 8 cm tall", "Dead hardwood stumps and logs",
    "Looks like a snuffed-out candle wick, or a tiny set of antlers.")
add("Auricularia auricula-judae",
    ["Floppy, ear-shaped, rubbery lobes", "Brown, with a fine velvety outside", "Often on elder branches"],
    "Ears 3 to 8 cm", "Elder, sometimes other hardwoods",
    "It dries to a hard black crisp, then swells back up when it rains.")
add("Fomitopsis betulina",
    ["Smooth, rounded bracket, only on birch", "Pale brown top, white underneath", "Thick, with a rubbery feel"],
    "Brackets 10 to 20 cm across", "Birch (living, dying or dead)",
    "Otzi, the 5,000-year-old ice mummy, was found carrying pieces of it.")
add("Amanita muscaria",
    ["Bright red cap with white flecks", "White gills and a ring on the stem", "Swollen bulb at the base"],
    "Cap 8 to 20 cm", "Soil under birch and pine",
    "The white flecks are scraps of the 'egg' it hatched from, and rain can wash them off.")
add("Rhytisma acerinum",
    ["Shiny black blotches on sycamore leaves", "Often a yellow halo round each blotch", "Easy to find from late summer"],
    "Blotches 1 to 2 cm across", "Sycamore and other maple leaves",
    "A leaf disease, not a mushroom. It does badly in polluted air, so it is a sign of clean air.")
add("Daedaleopsis confragosa",
    ["Brown-and-grey bracket, zoned like tree rings", "Pores underneath", "Scratch the pores and they turn pink"],
    "Brackets 5 to 15 cm", "Dead willow and other hardwoods",
    "Rub the underside and it blushes pink.")
add("Daldinia concentrica",
    ["Hard, shiny black lumps, like burnt buns", "Looks like coal on a branch", "Cut open: silvery rings inside"],
    "Lumps 2 to 9 cm", "Dead ash, mostly",
    "Folklore says to carry one in your pocket to ward off cramp.")
add("Scleroderma citrinum",
    ["Hard, warty, yellow-brown ball", "Cut open: dark purple-black inside", "Thick skin, almost no stem"],
    "5 to 10 cm across", "Soil in woods and heaths, often by paths",
    "Looks like a puffball but is not one. The thick skin and dark inside give it away.")
add("Coprinus comatus",
    ["Tall white, shaggy-scaled, bullet-shaped cap", "Edges turn black and drip", "Slim white stem with a loose ring"],
    "Up to 15 cm tall", "Grass, verges and disturbed ground",
    "It dissolves itself into black ink within hours of opening.")
add("Lycoperdon perlatum",
    ["Pear-shaped, white to pale brown", "Small spines that rub off", "Solid white inside when young"],
    "Up to 7 cm tall", "Soil on woodland floors and paths",
    "When ripe, a hole opens on top and spores puff out like smoke.")
add("Gliophorus psittacinus",
    ["Slimy, bright green cap when young", "Fades to yellow, pink and orange", "Waxy gills, slimy stem"],
    "Cap 1 to 4 cm", "Old, unfertilised grassland",
    "It starts out parrot-green and fades as it ages.")
add("Armillaria mellea",
    ["Honey-coloured caps in big clumps", "A ring on the stem", "Black bootlace strands under the bark"],
    "Cap 3 to 15 cm", "Base of living or dead trees",
    "Its black 'bootlaces' creep through the soil to reach new trees.")
add("Apioperdon pyriforme",
    ["Pear-shaped puffballs in tight clusters", "Growing on rotten wood, not soil", "White root-like strands at the base"],
    "2 to 4.5 cm", "Rotting stumps and logs",
    "Most puffballs grow in soil. This one grows on wood.")
add("Phallus impudicus",
    ["Smell first: strong, rotting-meat stench", "White 'egg' hatches into a tall pale stalk", "Slimy olive-green cap, covered in flies"],
    "10 to 20 cm tall", "Leaf litter in woods and gardens",
    "It grows from a soft white egg in a few hours, and the smell calls in flies to spread its spores.",
    smell="Rotting meat, carries a long way")
add("Laccaria amethystina",
    ["Vivid purple all over when fresh", "Thick, widely spaced gills", "Fades to dull pale brown as it dries"],
    "Cap 1 to 5 cm", "Soil in woods, often beech and oak",
    "It fades when it dries out, so the colour deceives you.")
add("Nectria cinnabarina",
    ["Tiny pink-orange pimples, packed together", "On dead twigs and branches", "Like drops of coral paint on bark"],
    "Pimples 1 to 2 mm", "Dead twigs and branches",
    "Tiny, but easy to find: coral-coloured dots on bare winter twigs.")
add("Cerioporus squamosus",
    ["Big, flat, fan-shaped bracket with brown scales", "Honeycomb pores underneath", "Short, fat stem with a black base"],
    "Up to 60 cm across", "Living and dead hardwoods, such as sycamore and elm",
    "Named after the dryads (tree spirits), who could use the big flat cap as a saddle.")
add("Tremella mesenterica",
    ["Bright yellow, wobbly, brain-like folds", "Soft and jelly-like", "On dead branches"],
    "2 to 7 cm", "Dead twigs and branches",
    "In dry weather it shrivels to a tiny orange crust, then plumps up again in the wet.")
add("Laetiporus sulphureus",
    ["Shelves of bright yellow and orange", "Soft and thick, in overlapping tiers", "Pores underneath, no gills"],
    "Shelves 10 to 40 cm across", "Oak, cherry, willow and yew, living or dead",
    "One clump can weigh several kilos, and it fades to pale chalk with age.")
add("Dacrymyces stillatus",
    ["Tiny orange jelly blobs", "On damp dead wood, often fence posts", "Dries to a thin orange crust"],
    "Blobs 2 to 5 mm", "Damp dead wood",
    "Rain turns the dry crusts back into little golden drops.")
add("Calocera viscosa",
    ["Bright yellow-orange, antler-like branches", "Tough and rubbery, not brittle", "Grows from buried conifer wood"],
    "3 to 8 cm tall", "Conifer stumps and buried roots",
    "Like a tiny set of golden antlers poking up from the ground.")
add("Hygrocybe coccinea",
    ["Deep scarlet, bell-shaped cap", "Waxy look and feel", "Waxy, thick gills"],
    "Cap 1.5 to 5 cm", "Old, unfertilised grassland",
    "Waxcaps vanish when a field is fertilised or ploughed, so finding them is a sign of ancient grassland.")
add("Boletus edulis",
    ["Fat, bun-brown, rounded cap", "Sponge-like pores, white then olive-yellow", "Thick stem with a fine white net near the top"],
    "Cap 7 to 25 cm", "Soil under beech, oak, spruce and pine",
    "Named for its bun-shaped cap. In Italy it is called porcino, which means 'little pig'.")
add("Imleria badia",
    ["Chestnut-brown, smooth cap", "Pores underneath, pale yellow", "Pores bruise blue-green when pressed"],
    "Cap 4 to 14 cm", "Soil under pine and spruce, sometimes oak",
    "Press the pores and a blue-green bruise spreads within a minute.")
add("Fistulina hepatica",
    ["Looks like a raw tongue or steak", "Fleshy, red, on oak or sweet chestnut", "Cut flesh is marbled and oozes red"],
    "10 to 25 cm", "Oak and sweet chestnut",
    "Cut it and it bleeds red juice, like raw meat.")
add("Oudemansiella mucida",
    ["Glossy white cap, almost see-through", "Slimy, in groups high on beech", "Slim stem with a ring"],
    "Cap 3 to 8 cm", "Beech trunks and fallen branches",
    "It looks like porcelain, but it is coated in slime.")
add("Tricholomopsis rutilans",
    ["Plum-purple cap covered in tiny scales", "Custard-yellow gills", "Grows on conifer stumps"],
    "Cap 4 to 10 cm", "Conifer stumps and logs, often pine",
    "Named for plum-coloured caps over custard-yellow gills.")
add("Meripilus giganteus",
    ["Huge rosette of overlapping brown fans", "Turns black where touched or damaged", "At the base of a beech tree"],
    "Clump up to 80 cm across", "Base of beech and other hardwoods",
    "It fruits at the foot of a tree, which can be a clue that the roots are rotting.")
add("Clavulinopsis helvola",
    ["Bright yellow, thin and unbranched", "Slender club or spindle shape", "In grass or moss"],
    "4 to 8 cm tall", "Soil in grassland and mossy woods",
    "It fruits late in the year, often in the same fields as waxcaps.")
add("Coprinellus disseminatus",
    ["Hundreds of tiny, pale bell-shaped caps", "Grooved caps, greyer in the middle", "On stumps, in dense crowds"],
    "Caps 0.5 to 1.5 cm", "Old stumps and buried roots",
    "One stump can carry thousands of caps, and they hardly turn to ink like their cousins.")
add("Macrolepiota procera",
    ["Very tall stem with a snakeskin pattern", "Big cap with shaggy scales and a central bump", "Double ring that slides on the stem"],
    "Cap 10 to 25 cm, stem up to 30 cm", "Grassy places, wood edges and clearings",
    "The cap can be as wide as a dinner plate.")
add("Exidia glandulosa",
    ["Black, glossy jelly blobs that merge", "Wrinkled and brain-like", "On fallen oak or hazel branches"],
    "Blobs 1 to 5 cm, merging", "Fallen oak and hazel branches",
    "Named witches' butter for its shiny black, buttery look.")
add("Ascocoryne sarcoides",
    ["Purple jelly cushions or small cups", "Tiny, in groups", "On dead hardwood stumps, esp. beech"],
    "0.5 to 2 cm", "Dead hardwood stumps and logs",
    "It has two looks: purple jelly lumps first, then little cups.")
add("Xylaria polymorpha",
    ["Black, finger-like clubs poking from wood", "Rough, dull surface", "Cut open: white inside, thin black skin"],
    "Fingers 3 to 8 cm tall", "Base of beech stumps and dead hardwood",
    "Looks like a buried hand reaching up from the ground.")
add("Chlorociboria aeruginascens",
    ["Tiny blue-green cups", "Blue-green stained wood is the giveaway", "On fallen oak"],
    "Cups 3 to 8 mm", "Fallen oak branches and logs",
    "The stain it leaves in the wood was used in Tunbridge ware, a kind of inlaid woodwork.")
add("Fomes fomentarius",
    ["Hoof-shaped, hard grey bracket", "Thick, with a hard crust and ridges", "On birch or beech"],
    "10 to 40 cm", "Birch and beech",
    "Also called tinder fungus: people once used it to carry fire.")
add("Marasmius rotula",
    ["Tiny white, ribbed parachute cap", "Black, hair-thin stem", "Gills joined to a ring, like a collar"],
    "Cap 0.5 to 1.5 cm", "Fallen twigs and woody litter in woods",
    "The gills attach to a small ring, like the lines of a parachute.")
add("Clavulina coralloides",
    ["White to cream coral-like branches", "Frilly, crested tips", "On the ground in woodland"],
    "3 to 8 cm tall", "Woodland soil",
    "It looks like a piece of sea coral, but it grows on a woodland floor.")
add("Ganoderma applanatum",
    ["Big, flat, woody bracket, grey-brown", "White pores underneath, turning brown when scratched", "Brown spore dust on nearby leaves"],
    "Up to 50 cm across", "Living and dead hardwoods, esp. beech",
    "Scratch the white underside and the drawing stays. Artists have etched pictures into it.")
add("Mycena haematopus",
    ["Burgundy red-brown, bell-shaped cap", "Snap the stem: dark red juice", "Small clumps on dead wood"],
    "Cap 1 to 3.5 cm", "Rotting hardwood stumps and logs",
    "Snap the stem and it bleeds dark red.")
add("Hydnum repandum",
    ["Pale orange-cream, irregular cap", "Soft spines, not gills, underneath", "Short, often off-centre stem"],
    "Cap 3 to 15 cm", "Soil in woods, under beech, oak and pine",
    "Turn it over: it has spines where other mushrooms have gills.")
add("Aleuria aurantia",
    ["Bright orange, wavy-edged cup", "Pale and slightly furry outside", "No stem, sits flat on the ground"],
    "Cups 2 to 10 cm", "Bare soil, gravel paths and verges",
    "It looks just like orange peel dropped on the ground.")
add("Geastrum triplex",
    ["A round spore ball sitting in a star", "Outer skin splits into a collar", "Small hole on top of the ball"],
    "Open star 5 to 10 cm", "Leaf litter in woods",
    "Earthstars start as a round ball, then split open into a star as they ripen.")
add("Auricularia mesenterica",
    ["Wavy, leathery shelf, hairy on top", "Ribbed purple-grey underside", "Tough and rubbery, in tiers"],
    "Shelves 3 to 12 cm", "Dead hardwood, esp. elm",
    "The underside looks like the stomach lining called tripe.")
add("Scutellinia scutellata",
    ["Tiny bright red-orange cup", "Dark hairs round the rim, like eyelashes", "On damp rotten wood"],
    "Cups 3 to 10 mm", "Damp rotten wood and wet soil",
    "A hand lens shows the eyelashes properly, and they are how it got its name.")
add("Mutinus caninus",
    ["Thin, pale, finger-like stalk", "Orange-red tip with dark olive slime", "Hatches from a half-buried pale egg"],
    "Up to 10 cm tall", "Leaf litter and rotting wood",
    "A smaller, much less smelly cousin of the stinkhorn.",
    smell="Faint, much weaker than the stinkhorn")
add("Clavaria fragilis",
    ["Thin white spindles in tufts", "Unbranched, hollow and fragile", "Often in grassland with waxcaps"],
    "2 to 7 cm tall", "Old grassland and mossy lawns",
    "Like a patch of tiny white fingers poking up through the grass.")
add("Coprinopsis picacea",
    ["White patches on a dark grey cap", "Egg-shaped, then bell-shaped cap", "Gills turn ink-black with age"],
    "Cap 4 to 8 cm, stem up to 20 cm", "Soil in beech woods, often on chalk",
    "Named for the magpie: the white veil patches stay on the cap.")

# ---- Batch 2: the species people most need to recognise safely, then the most recorded ----
add("Amanita phalloides",
    ["Olive-green to yellow-green, smooth cap", "White gills and a skirt-like ring", "Sac-like cup around the base of the stem"],
    "Cap 5 to 15 cm", "Soil under oak, beech and other broadleaf trees",
    "Behind most fatal mushroom poisonings. Even a small piece can be enough to kill.")
add("Galerina marginata",
    ["Small honey-brown cap, paler when dry", "Rusty-brown gills", "Thin ring on the stem, sometimes lost"],
    "Cap 1.5 to 5 cm", "Rotting wood, often in clusters",
    "Small, brown and easy to overlook, but deadly. It carries the same poison as the death cap.")
add("Amanita pantherina",
    ["Brown cap covered in neat white warts", "White gills and a ring on the stem", "Banded rim around the base of the stem"],
    "Cap 5 to 10 cm", "Soil under broadleaf and conifer trees",
    "Often mistaken for the blusher, but its flesh does not blush pink.")
add("Amanita rubescens",
    ["Flesh turns pink-red where cut or bruised", "Pinkish-brown cap with grey-pink warts", "Fine grooves on top of the ring"],
    "Cap 5 to 15 cm", "Soil in broadleaf and conifer woods",
    "It blushes pink where it is cut or nibbled.")
add("Amanita citrina",
    ["Pale lemon-yellow cap with pale patches", "White gills and a ring on the stem", "Rounded bulb at the base of the stem"],
    "Cap 5 to 10 cm", "Soil under beech and oak",
    "Its name is a warning: it is often confused with the death cap.",
    smell="Raw potato")
add("Paxillus involutus",
    ["Brown cap with a tightly rolled-under rim", "Gills run down the stem and bruise brown", "Funnel-shaped when older"],
    "Cap 5 to 12 cm", "Soil under birch and pine",
    "Its harm can build up over time, so a serious reaction can strike without warning.")
add("Clitocybe nebularis",
    ["Grey-brown, cloudy-looking, bloomy cap", "Cream gills that run down the stem", "Swollen base to the stem"],
    "Cap 6 to 20 cm", "Leaf litter in woods",
    "A late-autumn fungus, often in big rings or arcs.",
    smell="Sweet and heavy")
add("Hygrophoropsis aurantiaca",
    ["Orange, velvety cap with a rolled edge", "Crowded orange gills that fork", "Slim stem, the same colour"],
    "Cap 2 to 8 cm", "Heaths and conifer woods, on needles and litter",
    "Not a chanterelle at all: it has real thin gills, where the chanterelle has blunt ridges.")
add("Cantharellus cibarius",
    ["Egg-yolk yellow, funnel-shaped", "Blunt ridges, not true gills, running down the stem", "Faint smell of apricots"],
    "Cap 3 to 10 cm", "Soil under oak, beech and birch",
    "It smells faintly of apricots, but never rely on smell alone.",
    smell="Faint apricot")
add("Marasmius oreades",
    ["Buff-tan bell-shaped cap, paler when dry", "Wide, widely spaced pale gills", "Grows in rings or arcs in short grass"],
    "Cap 2 to 5 cm", "Lawns and short grass",
    "The rings can last for decades, and some are centuries old.")
add("Agaricus campestris",
    ["White cap in grass, not in woods", "Pink gills that darken to brown", "Thin ring that fades with age"],
    "Cap 4 to 10 cm", "Pastures and grassland",
    "The gills are never white. White gills in a similar mushroom can mean a deadly Amanita.")
add("Kuehneromyces mutabilis",
    ["Honey-brown cap, darker where damp", "Scaly ring, with scales below it", "Dense clusters on stumps"],
    "Cap 3 to 6 cm", "Dead hardwood stumps, esp. beech",
    "Easily confused with the deadly funeral bell, which grows on the same wood.")
add("Clitocybe rivulosa",
    ["Small, pale whitish-buff cap with faint zones", "Gills run down the stem", "On lawns, sometimes in fairy rings"],
    "Cap 2 to 5 cm", "Lawns and short grass",
    "It grows in the same places as the fairy ring champignon, and it is poisonous.")
add("Lepiota cristata",
    ["Small white cap with a ring of brick-red scales", "Smell of rubber or drains", "Slim stem with a thin ring"],
    "Cap 2 to 5 cm", "Leaf litter in woods, parks and gardens",
    "Small and smelly, and in the same family as some deadly dapperlings.",
    smell="Rubber or drains")
add("Chlorophyllum rhacodes",
    ["Big cap with shaggy brown scales", "Cut flesh turns orange-red, then brown", "Smooth stem with a ring and a swollen base"],
    "Cap 8 to 20 cm", "Soil in gardens, parks and woods",
    "Cut the flesh and it turns orange-red.")
add("Hebeloma crustuliniforme",
    ["Pale clay-brown cap, sticky when damp", "Gills weep tiny drops when young", "Smells of radish"],
    "Cap 4 to 10 cm", "Soil under broadleaf trees",
    "Its common name tells you what it is: poison pie.",
    smell="Radish")
add("Entoloma rhodopolium",
    ["Greyish-brown, thin cap, often flat", "White gills that turn pink with age", "On soil in broadleaf woods"],
    "Cap 4 to 10 cm", "Soil under broadleaf trees",
    "The pink gills come from pink spores. The whole pinkgill family does this.")
add("Coprinopsis atramentaria",
    ["Grey-brown, egg-shaped cap", "Edges turn to black ink", "Clusters from buried wood"],
    "Cap 3 to 8 cm", "Buried wood, stumps and disturbed ground",
    "It can make some people ill if they drink alcohol, even days later.")
add("Stereum hirsutum",
    ["Thin, leathery, wavy brackets in rows", "Orange-yellow and brown bands, hairy on top", "Smooth cream-grey underside, no pores"],
    "Brackets 1 to 5 cm", "Dead hardwood logs and branches",
    "One of the most recorded fungi in the UK, and you can find it all year.")
add("Laccaria laccata",
    ["Orange-pink to brown cap, paler when dry", "Thick, widely spaced pinkish gills", "Tough, stringy stem"],
    "Cap 1 to 6 cm", "Soil in woods and heaths",
    "It looks different wet and dry, which is why it is called the deceiver.")
add("Russula ochroleuca",
    ["Dull ochre-yellow cap", "Brittle white gills, snap like chalk", "White stem that greys with age"],
    "Cap 5 to 10 cm", "Soil in broadleaf and conifer woods",
    "Brittlegills snap like chalk when you bend the stem.")
add("Cuphophyllus virgineus",
    ["Pure white, waxy cap", "Thick gills running down the stem", "In old grassland"],
    "Cap 2 to 5 cm", "Old, unfertilised grassland",
    "A snowy white waxcap, and a sign of old grassland.")
add("Mycena galericulata",
    ["Grey-brown bell-shaped cap with grooves", "Pale gills that turn pink", "Tough slim stem, in clumps on wood"],
    "Cap 2 to 5 cm", "Dead hardwood stumps and logs",
    "One of the most common small mushrooms on wood in autumn.")
add("Coprinellus micaceus",
    ["Orange-brown grooved cap with glittery grains", "Clusters at the base of stumps", "Gills turn black with age"],
    "Cap 2 to 4 cm", "Buried wood and stumps",
    "The cap glitters with tiny grains when it is fresh.")
add("Rhodocollybia butyracea",
    ["Greasy-feeling brown cap, paler when dry", "Crowded white gills", "Stem with a swollen, spindle-shaped base"],
    "Cap 3 to 8 cm", "Leaf litter in woods",
    "The top feels like a smear of butter.")
add("Cuphophyllus pratensis",
    ["Orange-buff, waxy cap", "Thick, wide gills running down the stem", "In grass"],
    "Cap 2 to 8 cm", "Old, unfertilised grassland",
    "It likes grass that has never been ploughed or fertilised.")
add("Pluteus cervinus",
    ["Brown, fibrous cap, often streaked", "Gills white at first, then pink", "White stem with brown fibres"],
    "Cap 5 to 12 cm", "Dead wood, stumps and sawdust",
    "The gills turn pink as the spores ripen.")
add("Hygrocybe conica",
    ["Cone-shaped, orange to red cap", "Turns black where bruised, and with age", "Waxy, yellow gills"],
    "Cap 2 to 6 cm", "Grassland",
    "It turns black when handled, which is why it is called blackening.")
add("Bjerkandera adusta",
    ["Thin grey-brown brackets in tiers", "Smoky grey pore surface", "Thin, pale edge"],
    "Brackets 2 to 6 cm", "Dead hardwood logs and stumps",
    "The pores look like a puff of smoke: grey and soft.")
add("Xerocomellus chrysenteron",
    ["Dry brown cap that cracks, showing red", "Yellow pores that slowly bruise blue-green", "Reddish stem"],
    "Cap 3 to 8 cm", "Soil in woods",
    "The cap cracks and shows red flesh in the gaps.")
add("Leccinum scabrum",
    ["Dull brown, smooth cap", "White pores that stain brownish", "Slim stem with dark rough scales"],
    "Cap 5 to 15 cm", "Soil under birch",
    "Always with birch: no birch, no birch bolete.")
add("Lepista nuda",
    ["Violet-lilac all over when young", "Lilac gills", "Sweet, fruity smell"],
    "Cap 6 to 12 cm", "Soil in woods, hedges and compost",
    "Late in the year and lilac. Webcaps that look similar have rusty-brown gills.",
    smell="Sweet and fruity")
add("Hygrocybe chlorophana",
    ["Golden-yellow, sticky cap", "Pale yellow gills", "Slippery stem, the same colour"],
    "Cap 2 to 6 cm", "Old, unfertilised grassland",
    "A bright yellow, slimy waxcap that glows in short grass.")
add("Russula cyanoxantha",
    ["Cap mixes lilac, green and purple", "Gills bend instead of snapping, and feel greasy", "White stem"],
    "Cap 5 to 12 cm", "Soil under beech and oak",
    "Unlike most brittlegills, its gills bend instead of snapping.")
add("Flammulina velutipes",
    ["Orange-brown, slimy cap", "Dark velvety stem, darkest at the base", "Clusters on wood in winter"],
    "Cap 2 to 6 cm", "Dead hardwoods, esp. elm",
    "One of the few mushrooms you can find in frost.")
add("Pleurotus ostreatus",
    ["Oyster-shaped grey-brown to blue-grey cap", "White gills running into a short side stem", "Overlapping shelves on wood"],
    "Cap 5 to 15 cm", "Dead hardwoods, esp. beech",
    "Shaped like an oyster shell, and often found in cold weather.")
add("Clitopilus prunulus",
    ["Chalky, floury white-grey cap", "Pinkish gills running down the stem", "Smell of fresh flour"],
    "Cap 3 to 10 cm", "Soil in woods",
    "It smells like flour, which is how it got the name the miller.",
    smell="Fresh flour")
add("Calocybe gambosa",
    ["Creamy-white, thick-fleshed cap", "Crowded white gills", "Appears in spring, often in rings"],
    "Cap 5 to 15 cm", "Grassland, verges and woodland edges",
    "A spring mushroom, said to appear around St George's Day, 23 April.",
    smell="Fresh flour")
add("Hypoxylon fragiforme",
    ["Hard red-brown balls on beech", "Surface covered in tiny pimples", "Turns black with age"],
    "Balls 4 to 10 mm", "Dead beech wood",
    "A little red-brown ball that goes black as it ages.")
add("Stereum rugosum",
    ["Hard, flat crust on dead wood", "Grey-brown surface", "Scratch it and it bleeds red"],
    "Patches up to 20 cm", "Dead hazel, beech and other hardwoods",
    "Scratch it and it bleeds red.")


out = Path(__file__).resolve().parent / "quick_notes.json"
out.write_text(json.dumps(N, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"Wrote {len(N)} entries to {out}")
