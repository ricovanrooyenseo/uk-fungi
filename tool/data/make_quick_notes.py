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


# ---- Batch 3: the next species with seasons (most recorded first) ----
add("Mycena galopus",
    ["Small grey-brown bell cap, grooved", "Snap the stem: white milky juice", "Very thin, hair-like stem"],
    "Cap 0.5 to 1.5 cm", "Leaf litter in woods",
    "Snap the stem and it oozes white 'milk', which is unusual for a bonnet.")
add("Gymnopus dryophilus",
    ["Tan to orange-brown cap, paler at the edge", "Crowded, narrow whitish gills", "Smooth, slim stem, in troops"],
    "Cap 2 to 6 cm", "Leaf litter, esp. under oak and beech",
    "One of the first toughshanks of the year, from about May.")
add("Mycena pura",
    ["Lilac to pink-purple cap, grooved", "Pale gills", "Strong smell of radish"],
    "Cap 2 to 6 cm", "Leaf litter in woods",
    "The radish smell is the giveaway, and it is poisonous.",
    smell="Radish")
add("Ganoderma adspersum",
    ["Big, hard, woody bracket", "Brown top coated in cocoa-like dust", "White pores that bruise brown"],
    "Up to 60 cm across", "Living hardwoods, esp. beech and horse chestnut",
    "It is perennial and woody, and adds a new layer each year.")
add("Russula adusta",
    ["Pale grey-brown cap, dips in the middle", "Whitish gills that slowly stain brown", "Flesh browns, then greys, when cut"],
    "Cap 6 to 15 cm", "Soil in conifer woods",
    "Cut or bruise it and the flesh slowly browns, then greys.")
add("Lactarius quietus",
    ["Reddish-brown cap with darker rings", "Cut the gills: watery white milk", "Under oak"],
    "Cap 4 to 9 cm", "Soil under oak",
    "Found under oak, nearly every time.")
add("Tubaria furfuracea",
    ["Small cinnamon-brown cap, fades paler", "Scurfy white fibres at the cap edge", "On twigs and woodchip"],
    "Cap 1 to 3 cm", "Twigs, woodchip and woody litter",
    "A late fungus of twigs and woodchip, found well into winter.")
add("Schizopora paradoxa",
    ["Flat, crust-like, cream to buff", "Pores split into little teeth with age", "On dead hardwood, often hazel"],
    "Patches up to 30 cm", "Dead hardwood",
    "The pores look like honeycomb that splits into tiny teeth.")
add("Collybiopsis peronata",
    ["Small tan-brown, leathery cap", "Yellowish gills", "Stem base covered in yellow-brown hairs"],
    "Cap 1 to 4 cm", "Leaf litter, esp. beech",
    "The base of the stem looks like a woolly sock.")
add("Amanita fulva",
    ["Orange-brown cap with grooved edge", "No ring on the stem", "Sac-like cup at the base"],
    "Cap 4 to 10 cm", "Soil under birch and other broadleaf trees",
    "An Amanita with no ring. It still has the sac at the base.")
add("Bolbitius titubans",
    ["Egg-yolk yellow, sticky cap", "Thin and ribbed, very delicate", "Fades paler, gills turn rusty"],
    "Cap 2 to 5 cm", "Dung, compost and rich grass",
    "Short-lived: a fresh yellow cap often lasts only a day.")
add("Paralepista flaccida",
    ["Orange-tan, funnel-shaped cap", "Gills run down the stem", "In troops in leaf litter"],
    "Cap 4 to 8 cm", "Leaf litter, often under conifers",
    "The cap dips into a bowl as it ages.")
add("Russula atropurpurea",
    ["Dark purple-black cap, blackest in the middle", "Cream gills", "White stem that greys with age"],
    "Cap 5 to 10 cm", "Soil under beech and oak",
    "Purple-black in the middle, paler purple at the edge.")
add("Gymnopilus penetrans",
    ["Orange-brown, fairly flat cap", "Yellow gills that gain rusty spots", "On conifer wood or needles"],
    "Cap 3 to 8 cm", "Conifer stumps, logs and needles",
    "The gills start yellow, then speckle with rusty brown.")
add("Hypoxylon fuscum",
    ["Hard rusty-brown to black balls", "Packed tightly in patches", "On dead hazel"],
    "Balls 2 to 5 mm", "Dead hazel and alder",
    "Mostly found on dead hazel.")
add("Jackrogersella multiformis",
    ["Hard black cushions with a rough crust", "On dead birch or beech", "Cushions merge into patches"],
    "Patches 1 to 10 cm", "Dead birch and beech",
    "It takes many shapes: lumps, cushions and crusts.")
add("Rickenella fibula",
    ["Tiny, bright orange, grooved cap", "Gills run down a thin orange stem", "Always growing in moss"],
    "Cap 0.5 to 1.5 cm", "Moss on lawns and in woods",
    "Tiny orange bells in the moss, and one of the most colourful small finds.")
add("Lactarius tabidus",
    ["Orange-brown, slightly wrinkled cap", "Cut the gills: watery white milk", "Under birch"],
    "Cap 3 to 6 cm", "Soil under birch",
    "A small milkcap that is almost always found under birch.")
add("Cystoderma amianthinum",
    ["Ochre-yellow, finely granular cap", "Pale, crowded gills", "Granular stem with a ring zone"],
    "Cap 2 to 5 cm", "Heath, grass, moss and conifer woods",
    "The surface looks as if it has been dusted with flour.")
add("Lactarius turpis",
    ["Sticky, dark olive-brown cap", "Cut the gills: white milk", "Often under birch"],
    "Cap 5 to 15 cm", "Soil under birch",
    "Dark, slimy and olive-brown, and it is poisonous.")
add("Chondrostereum purpureum",
    ["Thin bracket, hairy white-grey on top", "Lilac-purple underside", "On dead or sick hardwood"],
    "Brackets 1 to 3 cm", "Hardwoods, esp. plum and cherry",
    "It causes silver leaf disease in plum trees.")
add("Crepidotus variabilis",
    ["Small white to cream shells on wood", "Gills turn cinnamon", "No stem, or a tiny stub"],
    "Cap 0.5 to 2 cm", "Dead twigs and branches",
    "Tiny white shells on dead twigs, with gills that turn cinnamon.")
add("Trametes gibbosa",
    ["White to cream, lumpy bracket", "Maze-like pores underneath", "Often green at the base"],
    "Brackets 5 to 20 cm", "Beech stumps and logs",
    "It often turns green at the base from algae growing on it.")
add("Heterobasidion annosum",
    ["Flat, hard brown bracket at a tree base", "Cream pores underneath", "On conifer stumps or roots"],
    "Brackets 5 to 25 cm", "Conifer stumps and roots",
    "A serious tree disease: it rots conifer roots.")
add("Inocybe geophylla",
    ["Small, silky-white, cone-shaped cap", "Pale gills turn muddy brown", "Slim white stem"],
    "Cap 1 to 4 cm", "Soil in broadleaf and conifer woods",
    "Many fibrecaps contain muscarine, a poison that affects the nerves.")
add("Calocera cornea",
    ["Tiny yellow-orange rubbery spikes", "Unbranched, pointed", "On dead hardwood in groups"],
    "Spikes 0.5 to 1.5 cm", "Dead hardwood",
    "A miniature, spiky cousin of the stagshorn.")
add("Hygrocybe ceracea",
    ["Butter-yellow, waxy cap", "Widely spaced yellow gills", "In old grassland"],
    "Cap 1 to 3 cm", "Old, unfertilised grassland",
    "The colour of butter, and a waxcap of old grass.")
add("Hymenopellis radicata",
    ["Long root-like stem going down into the soil", "Slimy, wrinkled brown cap", "White, widely spaced gills"],
    "Cap 3 to 10 cm, stem up to 20 cm", "Buried hardwood roots",
    "The stem runs down like a root to the buried wood it grows from.")
add("Mycena vitilis",
    ["Grey-brown bell on a long thin stem", "Stem snaps cleanly", "In leaf litter"],
    "Cap 0.5 to 2 cm", "Leaf litter and buried twigs",
    "Bend the stem and it snaps cleanly.")
add("Diatrype stigma",
    ["Hard black crust on bark", "Tiny bumps, like pepper dots", "On dead branches"],
    "Crusts 5 to 50 cm", "Dead hardwood branches",
    "A black crust that looks like burnt skin on the bark.")
add("Candolleomyces candolleanus",
    ["Thin, pale cap, yellowish", "Veil scraps on the cap edge", "Gills turn purple-brown"],
    "Cap 2 to 6 cm", "Soil near broadleaf trees, and grass",
    "Fragile and quick to fall apart, which is what brittlestem means.")
add("Protostropharia semiglobata",
    ["Round, buttery, sticky yellow cap", "Slimy stem with a ring", "Gills dark grey-black"],
    "Cap 1 to 3 cm", "Dung and grass",
    "Always found on dung, out in the grass.")
add("Parasola plicatilis",
    ["Tiny, grey-brown, pleated parasol", "Opens flat like a fan", "Thin, hair-like stem"],
    "Cap 1 to 3 cm", "Lawns and short grass",
    "It opens like a tiny paper parasol, then collapses within a day.")
add("Gymnopus confluens",
    ["Small buff cap with fine hairs", "Very crowded, narrow gills", "Hairy stems, in tufts"],
    "Cap 1 to 4 cm", "Leaf litter in woods",
    "It grows in tufts, and the stems are covered in tiny hairs.")
add("Byssomerulius corium",
    ["Flat, thin crust, pale cream-pink", "Net-like ridges underneath", "Edge peels slightly"],
    "Patches 5 to 20 cm", "Dead hardwood",
    "The surface looks like a fine net.")
add("Russula nobilis",
    ["Pale rose-pink cap", "White gills", "Always under beech"],
    "Cap 4 to 8 cm", "Soil under beech",
    "Called a sickener for a reason: it is poisonous.")
add("Clitocybe fragrans",
    ["Small, pale buff to grey cap", "Gills run down the stem", "Sweet smell of aniseed"],
    "Cap 2 to 5 cm", "Leaf litter in woods",
    "It smells of aniseed, but it is poisonous.",
    smell="Aniseed")
add("Entoloma conferendum",
    ["Small, grey-brown, silky cap", "Gills turn pink", "Star-shaped spores under a microscope"],
    "Cap 1 to 4 cm", "Grassland and open woodland",
    "Its spores are shaped like stars, which you need a microscope to see.")
add("Lactarius blennius",
    ["Slimy, grey-olive cap with darker spots", "Cut the gills: white milk", "Under beech"],
    "Cap 4 to 9 cm", "Soil under beech",
    "Slimy, olive-green and nearly always under beech.")
add("Suillus grevillei",
    ["Bright yellow-orange, sticky cap", "Yellow pores", "Under larch"],
    "Cap 4 to 10 cm", "Soil under larch",
    "It only grows under larch, which gives it away.")
add("Rhodocollybia maculata",
    ["White cap that gets rusty spots", "Crowded white gills with rusty marks", "Tough stem"],
    "Cap 5 to 12 cm", "Leaf litter and needles in woods",
    "Rusty spots appear as it ages.")
add("Mycena inclinata",
    ["Greyish-brown bell with a wavy edge", "Dense clumps on oak stumps", "Slim stem, darker at the base"],
    "Cap 2 to 4 cm", "Dead oak stumps and logs",
    "A bonnet that clusters on oak stumps.")


# ---- Batch 4: more species with seasons ----
add("Hygrocybe punicea",
    ["Large, deep blood-red, waxy cap", "Thick yellow-orange gills", "Stout, fibrous stem"],
    "Cap 4 to 10 cm", "Old, unfertilised grassland",
    "One of the biggest waxcaps, and a deep red.")
add("Clavulinopsis corniculata",
    ["Yellow, with thin curved branches", "Branched like antlers", "In grass"],
    "3 to 8 cm tall", "Old grassland",
    "A meadow coral: branched like antlers, not a plain club.")
add("Mycena filopes",
    ["Small grey-brown bell cap", "Very long, wiry stem", "Smell of iodine"],
    "Cap 0.5 to 1.5 cm", "Leaf litter in woods",
    "The smell of iodine is the clue.",
    smell="Iodine")
add("Lacrymaria lacrymabunda",
    ["Brown, fibrous cap with ragged veil", "Gills turn black and weep drops", "Slender, shaggy stem"],
    "Cap 3 to 10 cm", "Disturbed ground and paths",
    "The gills 'weep' tiny drops when young.")
add("Lactarius subdulcis",
    ["Cinnamon-brown, smooth cap", "Cut the gills: white milk", "Under beech and oak"],
    "Cap 3 to 7 cm", "Soil under beech and oak",
    "A small, reddish-brown milkcap of broadleaf woods.")
add("Xylodon sambuci",
    ["White crust on dead elder", "Flat and patchy", "Looks like whitewash"],
    "Patches 10 to 50 cm", "Dead elder",
    "It looks like whitewash painted on dead elder.")
add("Psathyrella piluliformis",
    ["Reddish-brown cap, fading as it dries", "Clusters on stumps", "Gills turn dark brown"],
    "Cap 2 to 6 cm", "Stumps and buried hardwood",
    "The cap fades from reddish-brown as it dries.")
add("Polyporus leptocephalus",
    ["Funnel-shaped cap on a short stalk", "Thin, smooth, brown cap", "Black foot at the base of the stalk"],
    "Cap 3 to 10 cm", "Dead hardwood twigs and branches",
    "The black foot gives it away.")
add("Pholiota squarrosa",
    ["Dry, shaggy golden-brown scales", "Clumps at the base of trees", "Scaly stem with a ring"],
    "Cap 3 to 12 cm", "Base of trees and stumps",
    "The shaggy scales curl up at the tips.")
add("Collybiopsis ramealis",
    ["Tiny pale pinkish-buff caps in tufts", "Very thin, dark, wiry stems", "On twigs and branches"],
    "Cap 1 to 2 cm", "Dead twigs and branches",
    "Tiny parachutes in tufts on dead twigs.")
add("Hygrocybe reidii",
    ["Orange-yellow, honey-coloured waxcap", "Waxy, thick gills", "Sweet smell of honey"],
    "Cap 2 to 5 cm", "Old, unfertilised grassland",
    "It smells of honey.",
    smell="Honey")
add("Mycena leptocephala",
    ["Small grey-brown bell cap", "Slender stem", "Smell of bleach"],
    "Cap 1 to 2.5 cm", "Leaf litter, esp. under conifers",
    "The smell of bleach is the clue.",
    smell="Bleach")
add("Hygrocybe insipida",
    ["Small orange-yellow, waxy cap", "Pale yellow gills", "Slim stem"],
    "Cap 1 to 3 cm", "Lawns and old grassland",
    "A small waxcap of lawns and old grass.")
add("Hygrocybe quieta",
    ["Orange-buff, shiny, greasy-looking cap", "Pale orange gills", "Stem the same colour"],
    "Cap 2 to 5 cm", "Old, unfertilised grassland",
    "The cap looks greasy, which is why it is called oily.")
add("Lycoperdon nigrescens",
    ["Round puffball with dark spines in clusters", "Spines fall off, leaving a net pattern", "Turns brown with age"],
    "2 to 5 cm across", "Heaths, moors and conifer woods",
    "Dark spines in clumps, like a tiny hedgehog.")
add("Mycena epipterygia",
    ["Small yellow-grey bell cap, sticky", "Yellow, slimy stem", "Stem skin peels like a sleeve"],
    "Cap 0.5 to 2 cm", "Moss, grass and conifer litter",
    "The slimy stem skin peels off like a sleeve.")
add("Russula fellea",
    ["Pale straw-yellow cap", "Pale buff gills", "Smell of geraniums"],
    "Cap 4 to 9 cm", "Soil under beech",
    "It smells of geraniums.",
    smell="Geranium")
add("Russula betularum",
    ["Pale pink cap with a whitish middle", "Brittle white gills", "Under birch"],
    "Cap 3 to 6 cm", "Soil under birch",
    "Delicate and pink, found under birch, and it is poisonous.")
add("Panaeolus papilionaceus",
    ["Grey-brown bell cap with veil teeth at the rim", "Gills mottled grey and black", "Slim stem"],
    "Cap 1 to 4 cm", "Dung and rich grass",
    "The gills look mottled, with dark and pale patches.")
add("Phlebia radiata",
    ["Orange-pink, wavy crust", "Radiating ridges", "On dead hardwood"],
    "Patches 2 to 10 cm", "Dead hardwood",
    "The radiating ridges give it a petal-like pattern.")
add("Crepidotus mollis",
    ["Soft, fan-shaped, pale brown shells", "Top skin peels like jelly", "Gills pale, then brown"],
    "Cap 1 to 6 cm", "Dead hardwood",
    "The top skin peels off like jelly.")
add("Trichaptum abietinum",
    ["Thin, tiered brackets, grey and hairy on top", "Violet pores underneath on young ones", "On dead conifer wood"],
    "Brackets 1 to 4 cm", "Dead conifer wood",
    "Young pores are bright violet, then fade to brown.")
add("Stereum gausapatum",
    ["Hard, thin crust on dead oak", "Brown, with a wavy edge", "Scratch it and it bleeds red"],
    "Patches 5 to 20 cm", "Dead oak",
    "Scratch it and it bleeds red, like its cousin on hazel.")
add("Kretzschmaria deusta",
    ["Grey crust at the base of a tree, white edge", "Turns black and brittle with age", "On beech and maple"],
    "Patches up to 30 cm", "Base of living hardwoods",
    "It rots the base of a tree, and trees can fall without warning.")
add("Gliophorus laetus",
    ["Slimy, orange-pink to grey-green cap", "Slimy, glossy stem", "Old grass and heath"],
    "Cap 1 to 4 cm", "Old grassland and heath",
    "Slimy and changeable in colour, a waxcap of old grass.")
add("Gliophorus irrigatus",
    ["Grey-brown, very slimy cap", "Slimy stem", "In old grass"],
    "Cap 1.5 to 5 cm", "Old, unfertilised grassland",
    "Very slimy, like a snail has been over it.")
add("Hymenochaete rubiginosa",
    ["Tough, leathery, rusty-brown bracket", "Grows in rows", "Mostly on dead oak"],
    "Brackets 2 to 6 cm", "Dead oak",
    "Rusty-brown, as tough as leather, and mostly on oak.")
add("Phaeolus schweinitzii",
    ["Big, velvety yellow-green to brown rosette", "Greenish-yellow pores that bruise brown", "At the base of conifers"],
    "Up to 40 cm across", "Base of conifers",
    "It has been used to dye wool in yellow-green shades.")
add("Mycena polygramma",
    ["Grey bell cap, grooved", "Stem lined with fine silvery grooves", "On wood and litter"],
    "Cap 1 to 4 cm", "Rotting wood and litter",
    "The stem is lined with fine grooves.")
add("Exidia nucleata",
    ["Translucent white jelly blobs", "Merge into wobbly masses", "On dead hardwood"],
    "Masses 2 to 10 cm", "Dead hardwood",
    "It looks like frogspawn on dead wood.")
add("Infundibulicybe geotropa",
    ["Big tan funnel with a central bump", "Gills run down the stem", "In large troops or rings"],
    "Cap 8 to 20 cm", "Soil in woods",
    "It can form huge rings with dozens of funnels.")
add("Lactarius glyciosmus",
    ["Small grey-lilac cap", "Cut the gills: white milk", "Smell of coconut"],
    "Cap 3 to 6 cm", "Soil under birch",
    "It really does smell of coconut.",
    smell="Coconut")
add("Tricholoma fulvum",
    ["Sticky, chestnut-brown cap", "Yellow gills with rusty spots", "Under birch"],
    "Cap 5 to 10 cm", "Soil under birch",
    "It is nearly always found with birch.")
add("Porpolomopsis calyptriformis",
    ["Pale pink, pointed cap", "Cap edge splits", "In old grassland"],
    "Cap 3 to 9 cm", "Old, unfertilised grassland",
    "A pink waxcap, and a sign of old grassland.")
add("Russula fragilis",
    ["Small purple-pink cap, grooved edge", "Brittle white gills", "Under broadleaf trees"],
    "Cap 2 to 5 cm", "Soil under broadleaf trees",
    "Fragile by name and by nature.")
add("Exidia thuretiana",
    ["Pale cream-white jelly lobes", "Brain-like, on dead hardwood", "Hard when dry"],
    "Masses 2 to 8 cm", "Dead hardwood, esp. beech",
    "Soft and pale when wet, a tiny crust when dry.")


# ---- Batch 5: the rest of the species with seasons (Liberty cap and Mycena arcangeliana skipped on purpose) ----
add("Lactarius rufus",
    ["Dull red-brown cap with a small central bump", "Cut the gills: white milk", "Under pine, on heathy ground"],
    "Cap 4 to 10 cm", "Soil under pine and birch",
    "Plain red-brown with white milk, and it carries a caution label.")
add("Xerocomus subtomentosus",
    ["Olive-brown cap with a suede feel", "Wide yellow pores", "Pores bruise only faintly blue-green"],
    "Cap 4 to 10 cm", "Soil in broadleaf woods",
    "The cap feels like suede.")
add("Suillus luteus",
    ["Slimy, chocolate-brown cap", "Ring on the stem", "Yellow pores, under pine"],
    "Cap 5 to 10 cm", "Soil under pine",
    "Slimy cap, ring on the stem, and always near pine.")
add("Phloeomana speirea",
    ["Tiny, fragile white-grey bell", "Grooved cap", "In groups on fallen twigs"],
    "Cap 0.5 to 1.5 cm", "Dead twigs and branches",
    "Tiny fragile bells on fallen twigs.")
add("Gymnopus fusipes",
    ["Clustered at the base of oak", "Tough, twisted, spindle-shaped stems", "Red-brown cap"],
    "Cap 3 to 8 cm", "Base of oak and other hardwoods",
    "Twisted, spindle-shaped stems in clusters at oak bases.")
add("Crepidotus cesatii",
    ["Small whitish fan, slightly hairy", "Very short stalk off to one side", "On twigs and branches"],
    "Cap 0.5 to 2.5 cm", "Dead twigs and branches",
    "A small, hairy white fan with a very short stalk.")
add("Chalciporus piperatus",
    ["Small copper-brown cap", "Cinnamon-coloured pores", "Bright yellow base to the stem"],
    "Cap 3 to 7 cm", "Soil under conifers and birch",
    "Copper-coloured pores and a bright yellow stem base.")
add("Lycoperdon excipuliforme",
    ["Tall, pestle shape", "Rounded head on a thick stem", "Top breaks open with age"],
    "Up to 20 cm tall", "Grassland and woodland edges",
    "Shaped like a pestle: a rounded head on a thick stem.")
add("Infundibulicybe gibba",
    ["Pale buff funnel", "Gills run down the stem", "In leaf litter"],
    "Cap 4 to 8 cm", "Leaf litter in woods",
    "A neat buff funnel in the leaf litter.",
    smell="Mild, almond-like")
add("Megacollybia platyphylla",
    ["Grey-brown, streaky cap", "Wide, widely spaced white gills", "White root-like cords at the base"],
    "Cap 5 to 12 cm", "Rotting wood and buried roots",
    "White, root-like cords at the base give it away.")
add("Mycena tenerrima",
    ["Tiny white cap", "Frosted, powdery look", "On twigs and bark"],
    "Cap 0.5 to 1 cm", "Bark and twigs of hardwoods",
    "A tiny white cap that looks dusted with frost.")
add("Coprinopsis lagopus",
    ["Fragile, pale grey, hairy cap", "Opens flat, then curls back", "Dissolves into black ink"],
    "Cap 1 to 3 cm", "Rotting wood and leaf litter",
    "It is fragile and gone within hours.")
add("Agaricus sylvaticus",
    ["Scaly brown cap", "Flesh turns red when cut", "Ring on stem, pink gills turning dark brown"],
    "Cap 6 to 12 cm", "Soil in conifer woods",
    "A close look-alike, the yellow stainer, is poisonous.")
add("Russula vesca",
    ["Pinkish-brown cap", "The cap skin stops short of the edge", "Brittle white gills"],
    "Cap 5 to 10 cm", "Soil in broadleaf woods",
    "The cap skin stops short of the rim, leaving a bare edge.")
add("Panellus stipticus",
    ["Small tan fan or kidney shape", "Short stalk off to one side", "Tiers on dead wood"],
    "Cap 1 to 3 cm", "Dead hardwood",
    "Small, tough tan fans stacked in tiers on dead wood.")
add("Clavulina cinerea",
    ["Grey to lilac-grey coral", "Branches flattened and blunt at the tips", "On soil"],
    "3 to 8 cm tall", "Soil in woods",
    "A grey coral with blunt, flattened branches.")
add("Lactarius torminosus",
    ["Pink cap with a shaggy, woolly rim", "Cut the gills: white milk", "Under birch"],
    "Cap 4 to 12 cm", "Soil under birch",
    "Shaggy-rimmed pink cap under birch, and it is poisonous.")
add("Suillus bovinus",
    ["Orange-brown, tacky cap", "Large, irregular olive-yellow pores", "No ring, under pine"],
    "Cap 4 to 10 cm", "Soil under pine",
    "Big, irregular pores, no ring, and pine nearby.")
add("Lycoperdon pratense",
    ["Small, pale, flat-topped puffball", "Fine grains on the surface", "In short grass"],
    "Cap 2 to 5 cm", "Short grass and lawns",
    "A small pale puffball of short grass.")
add("Atheniella flavoalba",
    ["Small ivory bell cap", "Pale yellow tint in the middle", "Slim, pale stem"],
    "Cap 1 to 2 cm", "Litter in woods",
    "A delicate ivory bell with a hint of yellow.")
add("Cyanosporus caesius",
    ["Soft, pale bracket", "Pores bruise blue-grey", "On conifer wood"],
    "Brackets 2 to 6 cm", "Dead conifer wood",
    "Soft and pale, and it bruises blue-grey.")
add("Psathyrella corrugis",
    ["Pale brown, brittle cap", "Reddish edge to the cap", "Gills turn dark brown"],
    "Cap 2 to 4 cm", "Soil, lawns and woodland edges",
    "Brittle and pale, with a reddish edge.")
add("Gymnopus androsaceus",
    ["Tiny brown parachute cap", "Black, wiry stem", "On fallen pine needles"],
    "Cap 0.5 to 1.5 cm", "Fallen conifer needles",
    "Tiny parachutes on black wires, on pine needles.")
add("Pluteus salicinus",
    ["Grey-brown cap, often with a blue-green tint", "Blue-green tint at the stem base", "Pink gills"],
    "Cap 3 to 8 cm", "Dead willow and other hardwood",
    "Look for a blue-green tint at the stem base.")
add("Amanita excelsa",
    ["Grey-brown cap with grey warts", "Ring on the stem, fine grooves on top", "Bulbous base"],
    "Cap 6 to 12 cm", "Soil in broadleaf woods",
    "Easily confused with the poisonous panther cap.")
add("Leccinum versipelle",
    ["Orange cap", "Black scales on a pale stem", "Under birch"],
    "Cap 8 to 20 cm", "Soil under birch",
    "An orange cap over a black-scaled stem, under birch.")
add("Inonotus hispidus",
    ["Large, shaggy, rusty-orange bracket", "Fur-like surface", "On living ash and apple"],
    "Brackets 10 to 30 cm", "Living and dead ash, apple and other hardwoods",
    "Rusty and shaggy, as if wearing a fur coat.")
add("Amaropostia stiptica",
    ["Soft white bracket", "Pores fine and white", "Can weep droplets"],
    "Brackets 3 to 10 cm", "Dead conifer wood",
    "A soft white bracket that can weep droplets.")
add("Russula sardonia",
    ["Violet-purple cap", "Primrose-yellow gills", "Under pine"],
    "Cap 4 to 10 cm", "Soil under pine",
    "Purple cap, yellow gills, and it is poisonous.")
add("Picipes badius",
    ["Glossy, deep chestnut-brown funnel", "Black stem", "Tiny pores"],
    "Cap 5 to 15 cm", "Dead hardwood and fallen branches",
    "Glossy chestnut funnel on a black stem.")
add("Mycena sanguinolenta",
    ["Small pink-brown bell cap", "Gill edges red-brown", "Stem oozes red when damaged"],
    "Cap 0.5 to 1.5 cm", "Leaf and needle litter",
    "The stem oozes red when damaged.")
add("Inocybe lilacina",
    ["Silky lilac cap", "Small pointed bump in the middle", "Lilac-tinted stem"],
    "Cap 1 to 3 cm", "Soil in broadleaf and conifer woods",
    "Lilac, silky, and poisonous.")


# ---- Batch 6: remaining species with seasons, part 1 (Liberty cap and Wavy cap left out on purpose: controlled substances) ----
add("Mycena arcangeliana",
    ["Grey-brown bell cap, often olive-tinted", "Blue-green tint at the stem base", "Smell of iodine"],
    "Cap 1 to 3 cm", "Dead hardwood and stumps",
    "A grey bonnet with a blue-green stem base. Many bonnets look alike.",
    smell="Iodine")
add("Clavulina rugosa",
    ["White to cream club", "Wrinkled, rarely branched", "On soil in woods"],
    "3 to 10 cm tall", "Soil in woods",
    "A pale, wrinkled club that is rarely branched.")
add("Russula emetica",
    ["Shiny, bright cherry-red cap", "White gills and white stem", "Often in damp moss, under pine"],
    "Cap 4 to 8 cm", "Soil under pine, often in moss",
    "A bright red russula that makes people ill, hence the name.")
add("Cuphophyllus russocoriaceus",
    ["Small white to cream, waxy cap", "Thick, widely spaced gills", "Smell of cedarwood"],
    "Cap 1.5 to 4 cm", "Old, unfertilised grassland",
    "It smells like freshly sharpened pencils.",
    smell="Cedarwood")
add("Mensularia radiata",
    ["Small, rusty-brown hoof shape", "Silky, zoned top", "Almost always on alder"],
    "Brackets 3 to 10 cm", "Dead and dying alder",
    "A tough rusty bracket that is almost always on alder.")
add("Armillaria gallica",
    ["Honey-coloured cap with small scales", "Ring on the stem", "Stem swells into a bulb at the base"],
    "Cap 3 to 8 cm", "Wood, roots and buried stumps",
    "The stem swells into a bulb at the base.")
add("Clitocybe odora",
    ["Blue-green cap that fades", "Gills run down the stem", "Smell of aniseed"],
    "Cap 3 to 8 cm", "Leaf litter in woods",
    "Aniseed smell, but other pale funnels look similar and some are poisonous.",
    smell="Aniseed")
add("Pseudosperma rimosum",
    ["Straw to ochre, conical cap", "Fibres split along the cap", "Pale, fibrous stem"],
    "Cap 3 to 8 cm", "Soil under broadleaf trees",
    "The cap splits along its fibres, and it is poisonous.")
add("Agaricus arvensis",
    ["Large, white cap that yellows with age", "Double ring like a cogwheel", "Gills pink, then dark brown"],
    "Cap 8 to 20 cm", "Grassland and pasture",
    "Aniseed smell, but the yellow stainer, a poisonous look-alike, is similar.",
    smell="Aniseed")
add("Lactarius pyrogalus",
    ["Grey-buff cap with faint rings", "Cream-yellow gills", "Under hazel"],
    "Cap 4 to 8 cm", "Soil under hazel",
    "A grey-buff milkcap found under hazel.")
add("Russula claroflava",
    ["Bright lemon-yellow cap", "White gills", "Flesh greys with age"],
    "Cap 5 to 10 cm", "Damp soil under birch",
    "Bright yellow, and it greys with age.")
add("Daedalea quercina",
    ["Thick, corky, cork-coloured bracket", "Maze-like pores underneath", "On oak"],
    "Brackets 5 to 20 cm", "Dead oak wood",
    "A maze of slots on the underside, almost always on oak.")
add("Clavulinopsis fusiformis",
    ["Bright yellow spindles", "Grow in tight bunches", "In grass"],
    "6 to 15 cm tall", "Old grassland",
    "Bright yellow spindles in tight bunches in the grass.")
add("Agaricus xanthodermus",
    ["White, often squarish cap", "Stains bright yellow where damaged", "Smell of ink or disinfectant"],
    "Cap 6 to 15 cm", "Lawns, gardens and grassland",
    "Stains bright yellow where damaged, and it is poisonous.",
    smell="Ink or disinfectant")
add("Calvatia gigantea",
    ["Huge, smooth white ball", "Grows on the ground, no stem", "Turns yellow-brown and dusty"],
    "20 to 60 cm across", "Meadows, hedge bottoms and gardens",
    "As big as a football, and sometimes bigger.")
add("Volvopluteus gloiocephalus",
    ["Grey-white, sticky cap", "Pink gills", "Sack-like cup at the base, no ring"],
    "Cap 5 to 12 cm", "Compost, rich soil and mulch",
    "A sack-like cup at the base, a feature shared with deadly amanitas.")
add("Stereum sanguinolentum",
    ["Thin grey-brown crust on conifer wood", "Wavy edge", "Bleeds red when scratched"],
    "Patches 3 to 10 cm", "Dead conifer wood",
    "Scratch it and it bleeds red.")
add("Lyophyllum decastes",
    ["Dense clumps of grey-brown caps", "White gills", "Often on bare, disturbed ground"],
    "Cap 5 to 12 cm", "Disturbed soil and tracks",
    "Dense clumps of grey-brown caps, often by paths and tracks.")
add("Stropharia aeruginosa",
    ["Slimy, blue-green cap", "White flecks on the cap edge", "Ring on the stem"],
    "Cap 3 to 8 cm", "Woodland litter and grass",
    "Slimy and blue-green, though it fades to yellow.")
add("Rickenella swartzii",
    ["Tiny orange-brown cap", "Dark centre", "Gills run down the stem, in moss"],
    "Cap 0.5 to 1.5 cm", "Moss in grass and heath",
    "A tiny orange cap with a dark centre, in moss.")
add("Schizophyllum commune",
    ["Small, white-grey, hairy fan", "Gill-like folds that split lengthways", "On dead wood"],
    "Fans 1 to 4 cm", "Dead hardwood",
    "The gill-like folds split lengthways when they dry.")
add("Clavulinopsis luteoalba",
    ["Apricot-orange club", "Yellow tip", "Unbranched, in grass"],
    "3 to 8 cm tall", "Old grassland",
    "Apricot-coloured, with a yellow tip.")
add("Baeospora myosura",
    ["Small, tan to brown cap", "Very crowded, narrow gills", "Grows from buried cones"],
    "Cap 1 to 3 cm", "Buried conifer cones",
    "It grows from buried pine and spruce cones.")
add("Lactarius vietus",
    ["Grey-lilac to brown, sticky cap", "Cut the gills: white milk", "Milk turns grey as it dries"],
    "Cap 3 to 7 cm", "Damp soil under birch",
    "White milk that turns grey as it dries.")
add("Phaeotremella foliacea",
    ["Brown, frilly, rubbery jelly", "Leafy lobes", "On dead wood"],
    "Masses 3 to 10 cm", "Dead wood, on crust fungi",
    "A frilly, rubbery brown jelly on dead wood.")
add("Amanita vaginata",
    ["Grey cap with grooved edge", "No ring", "Sack-like cup at the base"],
    "Cap 4 to 10 cm", "Soil in broadleaf woods",
    "No ring, but a sack at the base. Deadly amanitas look similar.")
add("Tricholoma sulphureum",
    ["Sulphur-yellow cap and gills", "Yellow flesh", "Smell of coal gas"],
    "Cap 3 to 8 cm", "Soil under broadleaf and conifer trees",
    "Sulphur-yellow all over with a smell of coal gas, and it is poisonous.",
    smell="Coal gas")
add("Lactarius deliciosus",
    ["Orange cap with rings", "Carrot-orange milk", "Gills turn green where bruised"],
    "Cap 4 to 12 cm", "Soil under pine",
    "Orange milk, and green stains where bruised.")
add("Mycena acicula",
    ["Tiny orange cap", "Thin yellow stem", "On fallen twigs and litter"],
    "Cap 0.3 to 1 cm", "Leaf litter and twigs",
    "A tiny orange cap on a thin yellow stem.")
add("Laccaria proxima",
    ["Orange-brown, scaly cap", "Fibrous, scurfy, tall stem", "Pinkish-orange gills"],
    "Cap 3 to 8 cm", "Damp soil under conifers and heath",
    "Orange-brown with a tall, scurfy, fibrous stem.")
add("Tricholoma terreum",
    ["Grey, fine-scaly, conical cap", "White to grey gills", "Under pine"],
    "Cap 3 to 8 cm", "Soil under pine",
    "A plain grey knight, but the poisonous tiger tricholoma looks similar.")


# ---- Batch 7: remaining species with seasons, part 2 ----
add("Mycena aetites",
    ["Pale grey-brown bell cap", "Thin, pale stem", "In short grass"],
    "Cap 1 to 2 cm", "Short grass",
    "A drab grey bonnet of short grass.")
add("Craterellus tubaeformis",
    ["Yellow-brown funnel", "Hollow yellow stem", "Blunt ridges, not true gills"],
    "Cap 2 to 6 cm", "Moss and litter in woods",
    "Blunt wrinkled ridges under the cap instead of gills.")
add("Hebeloma mesophaeum",
    ["Brown cap with a darker centre", "Cobwebby veil on young ones", "Smell of radish"],
    "Cap 2 to 5 cm", "Soil under conifers",
    "Brown, with a radish smell, and it is poisonous.",
    smell="Radish")
add("Plicatura crispa",
    ["Tiny cream-tan fans", "Crimped, narrow gill folds", "In rows on dead branches"],
    "Fans 1 to 3 cm", "Dead hardwood branches",
    "Tiny crimped fans in rows on dead branches.")
add("Lentinus brumalis",
    ["Small brown funnel", "Pale pores underneath", "Thin, central stem"],
    "Cap 2 to 6 cm", "Fallen branches and dead wood",
    "A small brown polypore of winter and early spring.")
add("Lactarius camphoratus",
    ["Small, dark red-brown cap", "Cut the gills: white milk", "Smell of curry when dried"],
    "Cap 2 to 5 cm", "Soil under pine",
    "It smells of curry, especially as it dries.",
    smell="Curry")
add("Bovista plumbea",
    ["Small, round, white skin that peels", "Lead-grey ball beneath", "Small hole at the top"],
    "Ball 1 to 3 cm", "Short grass and dunes",
    "A lead-grey ball with a small hole at the top.")
add("Hygrocybe glutinipes",
    ["Small orange-red to yellow cap", "Very slimy cap", "Slimy, glossy stem"],
    "Cap 1 to 3 cm", "Old grassland",
    "Slimy on the cap and stem, a tiny waxcap of old grass.")
add("Scleroderma areolatum",
    ["Round, yellow-brown ball", "Scaly like a leopard", "Firm, dark purple-black inside"],
    "Ball 2 to 5 cm", "Soil in woods and gardens",
    "A scaly ball that is dark and firm inside, and it is poisonous.")
add("Sparassis crispa",
    ["Big, cream, curly lobes", "Looks like a cauliflower or sponge", "Base of conifers"],
    "20 to 40 cm across", "Base of conifers",
    "It looks like a big cream sponge at the base of a pine.")
add("Lactarius pubescens",
    ["Pale pinkish-white cap", "Shaggy rim", "Cut the gills: white milk"],
    "Cap 3 to 8 cm", "Soil under birch",
    "A pale, shaggy-rimmed milkcap under birch, treated as poisonous.")
add("Grifola frondosa",
    ["Big clump of overlapping grey-brown fans", "White pores underneath", "At the base of oak"],
    "20 to 60 cm across", "Base of oak and other hardwoods",
    "A big clump of overlapping grey-brown fans at the base of oak.")
add("Clitocybe vibecina",
    ["Small grey-brown funnel", "Dries paler", "Smell of meal"],
    "Cap 2 to 4 cm", "Conifer litter",
    "It smells of meal. Several small funnels look alike and some are poisonous.",
    smell="Meal")
add("Lactarius deterrimus",
    ["Orange cap with rings", "Orange milk turns wine-red", "Under spruce"],
    "Cap 4 to 10 cm", "Soil under spruce",
    "Orange milk that turns wine-red, found under spruce.")
add("Stereum subtomentosum",
    ["Tiers of velvety yellow-orange fans", "Zoned top", "Stains deeper yellow when scratched"],
    "Fans 3 to 8 cm", "Dead hardwood",
    "Velvety, yellow-orange tiers that deepen in colour when scratched.")
add("Pholiota gummosa",
    ["Sticky yellow-green cap", "Pale scales on the cap", "Green tint at the stem base"],
    "Cap 2 to 6 cm", "Buried wood and wood chips",
    "Look for green tints on the cap and the stem base.")
add("Russula xerampelina",
    ["Wine-red to olive-brown cap", "Cream gills that brown with age", "Smell of shrimp as it ages"],
    "Cap 5 to 12 cm", "Soil under conifers",
    "It smells of shrimp as it ages.",
    smell="Shrimp")
add("Coniophora puteana",
    ["Flat olive-brown crust", "Warty surface", "Pale edge"],
    "Patches 10 to 50 cm", "Damp, rotting wood, inside and out",
    "A flat olive-brown crust on damp wood, even in buildings.")
add("Hydnellum peckii",
    ["White velvety cap", "Blood-red droplets when young", "Spines, not gills, underneath"],
    "Cap 5 to 10 cm", "Soil under conifers",
    "Young ones ooze blood-red droplets.")
add("Thelephora terrestris",
    ["Brown, layered fan-shaped tufts", "Fibrous and tough", "On sandy, acid ground"],
    "Tufts 2 to 6 cm", "Sandy soil under conifers",
    "Layered brown fans that look like dried leaves on the ground.")
add("Hygrocybe miniata",
    ["Small scarlet cap", "Scaly, dry cap", "Orange stem"],
    "Cap 1 to 3 cm", "Damp, old grassland",
    "A tiny scarlet waxcap of damp, old grass.")
add("Entoloma sericellum",
    ["Small cream convex cap", "Gills turn pink with age", "Slender stem"],
    "Cap 1 to 3 cm", "Old grassland",
    "A little cream mushroom whose gills turn pink with age.")
add("Pleurotus cornucopiae",
    ["Cream-tan funnels in clusters", "Gills run down the stem", "Stems fused at the base"],
    "Cap 4 to 10 cm", "Dead hardwood, esp. elm",
    "Clusters of cream-tan funnels, fused at the base.")
add("Lactifluus vellereus",
    ["White, felty funnel", "Thick, widely spaced gills", "Cut the gills: white milk"],
    "Cap 10 to 25 cm", "Soil under broadleaf trees",
    "Thick, white and felty, like suede, and it has a caution label.")
add("Xerocomellus pruinatus",
    ["Matt, dark chestnut cap", "Yellow pores", "Yellow stem with a reddish tint"],
    "Cap 4 to 8 cm", "Soil in broadleaf woods",
    "A matt, dark chestnut cap above yellow pores.")
add("Cortinarius hemitrichus",
    ["Dark brown cap with white frosting", "Rust-brown gills", "Cobweb veil on young ones"],
    "Cap 2 to 5 cm", "Soil in broadleaf and conifer woods",
    "Webcaps are hard to tell apart and some are deadly.")
add("Rhodotus palmatus",
    ["Wrinkled, peach-pink cap", "Veined, net-like surface", "On dead elm"],
    "Cap 3 to 8 cm", "Dead elm and other hardwood",
    "A wrinkled, veined, peach-coloured cap, usually on elm.")
add("Suillus variegatus",
    ["Felty, sandy-yellow cap", "Olive-brown pores", "Under pine"],
    "Cap 5 to 12 cm", "Soil under pine",
    "A felty, sandy cap over olive-brown pores, under pine.")
add("Sarcomyxa serotina",
    ["Olive-green, velvety fan", "Yellow-orange gills", "On dead wood, late in the year"],
    "Cap 3 to 8 cm", "Dead hardwood",
    "Olive-green, velvety fans of late autumn and winter.")
add("Pseudoclitocybe cyathiformis",
    ["Dark grey-brown goblet", "Gills run down the stem", "Late autumn and winter"],
    "Cap 3 to 8 cm", "Soil and litter in woods",
    "A tall, dark, goblet-shaped funnel of late autumn.")
add("Rugosomyces carneus",
    ["Pale pink dome", "Pink-tinted stem", "In grass"],
    "Cap 1 to 4 cm", "Grassland",
    "A pale pink dome in grass, often late in the year.")
add("Agaricus sylvicola",
    ["White, slender cap that yellows", "Ring on the stem", "Smell of aniseed"],
    "Cap 6 to 10 cm", "Soil in woods",
    "Aniseed smell, but it can be mistaken for the poisonous yellow stainer.",
    smell="Aniseed")


# ---- Batch 8: remaining species with seasons, part 3 ----
add("Cortinarius anomalus",
    ["Brown cap, often with lilac tints", "Lilac cobweb veil on young ones", "Rust-brown gills"],
    "Cap 3 to 7 cm", "Soil in broadleaf and conifer woods",
    "Variable in colour. Webcaps are hard to tell apart and some are deadly.")
add("Stropharia caerulea",
    ["Slimy, blue-green cap", "Fades to yellow with age", "Ring on the stem"],
    "Cap 2 to 6 cm", "Grass, litter and gardens",
    "Blue-green and slimy, fading to yellow, much like the verdigris agaric.")
add("Entoloma sericeum",
    ["Dark brown, silky cap", "Gills turn pink with age", "Smell of meal"],
    "Cap 1 to 4 cm", "Old grassland",
    "A silky brown cap with a mealy smell, found in grass.",
    smell="Meal")
add("Tricholoma ustale",
    ["Sticky, chestnut cap", "Looks scorched", "Cream gills spotted brown"],
    "Cap 4 to 8 cm", "Soil under beech and other trees",
    "Sticky, chestnut and burnt-looking, and it is poisonous.")
add("Russula delica",
    ["Big white funnel", "Crowded white gills", "Green tint near the top of the stem"],
    "Cap 8 to 20 cm", "Soil in broadleaf woods",
    "A big white funnel with a faint green tint near the stem.")
add("Macrolepiota mastoidea",
    ["Pale cream cap with small scales", "Pointed bump on the cap", "Ring slides along the stem"],
    "Cap 6 to 12 cm", "Grassland and woodland edges",
    "A slender parasol. Some small dapperling look-alikes are deadly.")
add("Abortiporus biennis",
    ["Pink-brown rosette bracket", "Soft, spongy flesh", "Stains reddish-brown when touched"],
    "Rosettes 5 to 15 cm", "Stumps and buried hardwood",
    "A pink-brown rosette that stains reddish-brown when touched.")
add("Agrocybe praecox",
    ["Smooth, pale tan cap", "Ring on the stem", "Appears in spring"],
    "Cap 3 to 8 cm", "Grass, hedge bottoms and wood chips",
    "A spring mushroom with a smooth tan cap and a ring.")
add("Ramaria stricta",
    ["Dense, upright tan branches", "Pointed tips", "On dead wood"],
    "5 to 10 cm tall", "Dead hardwood",
    "Dense upright branches on dead wood. It can upset the stomach.")
add("Psathyrella spadiceogrisea",
    ["Grey-brown cap that dries paler", "Fragile, thin stem", "Appears in spring"],
    "Cap 2 to 5 cm", "Soil and litter in woods",
    "A fragile grey-brown mushroom that appears in spring.")
add("Trametes hirsuta",
    ["Grey, hairy, zoned fans", "Pale pore surface underneath", "On dead hardwood"],
    "Fans 3 to 10 cm", "Dead hardwood",
    "Hairy, grey, zoned fans with a pale underside.")
add("Polyporus tuberaster",
    ["Tan cap with dark fibre-like scales", "Big, angular pores", "Central stalk"],
    "Cap 5 to 15 cm", "Dead or buried hardwood",
    "It can grow from a buried, stone-like lump.")
add("Gloeophyllum sepiarium",
    ["Rusty-brown, hairy bracket", "Gill-like slots underneath", "Orange-yellow edge"],
    "Brackets 3 to 8 cm", "Dead conifer wood and old fences",
    "Rusty brackets with gill-like slots, often on conifer fence posts.")
add("Russula foetens",
    ["Ochre-brown, sticky cap", "Grooved cap edge", "Rancid, oily smell"],
    "Cap 5 to 12 cm", "Soil in broadleaf and conifer woods",
    "It smells unpleasant and oily, and it has a caution label.",
    smell="Rancid oil")
add("Panaeolus semiovatus",
    ["Egg-shaped, pale cap", "Ring on the stem", "Black, mottled gills"],
    "Cap 2 to 5 cm", "Dung and manured grass",
    "An egg-shaped cap on dung, with a ring and black gills.")
add("Hypholoma lateritium",
    ["Brick-red centre, paler rim", "Dense clumps on stumps", "Gills turn purple-brown"],
    "Cap 4 to 10 cm", "Stumps and dead hardwood",
    "Brick-red caps in clusters. Easily confused with poisonous sulphur tuft.")
add("Echinoderma asperum",
    ["Pointed, dark scales on a pale cap", "Ring on the stem", "Scaly stem below the ring"],
    "Cap 4 to 10 cm", "Soil in broadleaf woods",
    "Pointed dark scales on a pale cap. Some dapperling relatives are poisonous.")
add("Peziza badia",
    ["Chestnut-brown cup", "Wavy rim", "On bare soil or paths"],
    "Cup 3 to 8 cm", "Bare clay soil and tracks",
    "A chestnut-brown cup on bare soil and paths.")
add("Marasmius epiphyllus",
    ["Tiny white parachute", "Thin, dark, wiry stem", "On dead leaves and twigs"],
    "Cap 0.5 to 1 cm", "Fallen leaves and twigs, esp. ash",
    "A tiny white parachute on dead leaves and twigs.")
add("Clavaria fumosa",
    ["Pale smoky-grey spindles", "In tufts", "In grass"],
    "4 to 12 cm tall", "Old grassland",
    "Pale smoky-grey spindles in tufts, in grass.")
add("Agaricus augustus",
    ["Big, scaly brown cap", "Skirt-like ring with scales", "Smell of almond"],
    "Cap 10 to 25 cm", "Soil in woods, parks and gardens",
    "Large and scaly with an almond smell. Some Agaricus species are poisonous.",
    smell="Almond")
add("Chroogomphus rutilus",
    ["Slimy, copper-brown cap", "Grey-violet gills run down the stem", "Stem tapers to a point"],
    "Cap 3 to 8 cm", "Soil under pine",
    "A slimy copper cap with a tapered stem, under pine.")
add("Pseudoinonotus dryadeus",
    ["Big, pale-to-brown cushion", "Weeps amber droplets", "At the base of oak"],
    "10 to 30 cm across", "Base of oak",
    "It weeps amber droplets when fresh.")
add("Mycena pelianthina",
    ["Grey-lilac cap", "Dark edges on the gills", "Smell of radish"],
    "Cap 2 to 5 cm", "Leaf litter, esp. under beech",
    "Dark edges to the gills, and a radish smell.",
    smell="Radish")
add("Inocybe asterospora",
    ["Brown, fibrous cap", "Sharp central bump", "Cap edge cracks with age"],
    "Cap 2 to 5 cm", "Soil under broadleaf trees",
    "A brown, fibrous cap with a sharp bump, and it is poisonous.")
add("Lepista personata",
    ["Buff cap, lilac-blue stem", "Pale lilac gills", "In grass, often in rings"],
    "Cap 6 to 12 cm", "Grassland and pasture",
    "A lilac stem, but deadly webcaps can look similar.")
add("Bovista nigrescens",
    ["Round ball, white then brown-black", "Outer skin flakes off", "Hole opens at the top"],
    "Ball 3 to 6 cm", "Grassland",
    "A round ball that darkens to brown-black with age.")
add("Suillellus luridus",
    ["Olive-brown cap", "Red-orange pores that stain blue", "Red net pattern on the stem"],
    "Cap 6 to 15 cm", "Soil under broadleaf trees",
    "Red pores that stain blue, and a red net on the stem.")
add("Armillaria ostoyae",
    ["Dark brown cap with dense scales", "Thick ring with a yellow edge", "Clusters on wood and roots"],
    "Cap 4 to 10 cm", "Conifer and broadleaf wood and roots",
    "A dark honey fungus with dense scales and a thick, yellow-edged ring.")
add("Tricholoma scalpturatum",
    ["Grey-brown, silky, scaly cap", "Yellows with age", "Smell of meal"],
    "Cap 3 to 6 cm", "Soil under broadleaf and conifer trees",
    "Grey-brown and silky, yellowing as it ages, with a mealy smell.",
    smell="Meal")
add("Conocybe tenera",
    ["Rusty-ochre cone cap", "Very slim stem", "In grass"],
    "Cap 1 to 3 cm", "Grass and gardens",
    "Small brown cones in grass. A deadly look-alike is the fool's conecap.")
add("Russula caerulea",
    ["Purple-brown cap", "Pointed hump in the middle", "Under pine"],
    "Cap 5 to 10 cm", "Soil under pine",
    "A purple-brown cap with a pointed hump, under pine.")


# ---- Batch 9: remaining species with seasons, part 4 ----
add("Hygrophorus hypothejus",
    ["Slimy, olive-brown cap", "Yellow-orange gills", "Appears after the first frosts"],
    "Cap 3 to 7 cm", "Soil under pine",
    "Slimy olive cap with orange gills, appearing late in the year.")
add("Tapinella atrotomentosa",
    ["Big, brown, rolled-rim cap", "Thick, dark, velvety stem", "On conifer stumps"],
    "Cap 8 to 25 cm", "Conifer stumps and buried wood",
    "A thick, dark, velvety stem on a conifer stump. Reported as mildly toxic.")
add("Bovistella utriformis",
    ["Big, rounded puffball", "Cracks into a mosaic of plates", "Short, stalk-like base"],
    "Ball 10 to 20 cm", "Grassland and pasture",
    "It cracks into a mosaic of plates as it ages.")
add("Tubaria conspersa",
    ["Small, rust-brown cap", "Scattered white fibres on the cap", "Often on twigs and wood chips"],
    "Cap 1 to 3 cm", "Twigs, wood chips and hedge bottoms",
    "Small rust-brown caps flecked with white fibres.")
add("Gymnopus erythropus",
    ["Brown, rubbery cap", "Tough, red-brown stem", "Often in clusters on wood"],
    "Cap 1 to 3 cm", "Dead hardwood and litter",
    "A red-brown stem and a tough, rubbery texture.")
add("Auriscalpium vulgare",
    ["Small, hairy, kidney-shaped cap", "Spines underneath", "Long, hairy stem from a buried cone"],
    "Cap 1 to 2 cm", "Buried pine cones",
    "It grows from buried pine cones, with spines under a small hairy cap.")
add("Xerocomellus porosporus",
    ["Dull brown, velvety cap", "Cap cracks to show yellow flesh", "Yellow pores"],
    "Cap 4 to 8 cm", "Soil under broadleaf trees",
    "A dull brown cap that cracks to show yellow flesh.")
add("Phellinus pomaceus",
    ["Hard grey-brown to black cushion", "Rusty pores underneath", "On plum and cherry"],
    "Cushions 5 to 15 cm", "Living and dead plum and cherry",
    "A hard cushion on plum and cherry trees.")
add("Pleurotus dryinus",
    ["Pale, scaly cap", "Veil fragments on the cap edge", "Gills run down the stem"],
    "Cap 5 to 12 cm", "Trunks of broadleaf trees",
    "A pale oyster mushroom with veil fragments on the cap edge.")
add("Terana coerulea",
    ["Deep blue, velvety crust", "Flat on dead wood", "Most seen in winter"],
    "Patches 5 to 30 cm", "Dead hardwood and bark",
    "An intense blue, velvety crust on dead wood.")
add("Russula nitida",
    ["Purple-red cap with olive tints", "White to cream gills", "Damp birch woods"],
    "Cap 3 to 8 cm", "Damp soil under birch",
    "A purple cap with olive tints, found in damp birch woods.")
add("Cyathus striatus",
    ["Tiny shaggy brown cup", "Fluted walls inside", "Egg-like discs in the cup"],
    "Cup 1 to 1.5 cm", "Twigs and woody litter",
    "A tiny shaggy cup with fluted walls and egg-like discs inside.")
add("Hygrocybe acutoconica",
    ["Yellow, pointed cone cap", "Waxy and slippery", "Keeps its cone shape"],
    "Cap 2 to 7 cm", "Old grassland",
    "Yellow cone caps that stay pointed as they age.")
add("Exidia recisa",
    ["Amber-brown jelly lobes", "Ear-shaped", "On willow twigs"],
    "Lobes 1 to 3 cm", "Dead willow twigs",
    "Amber-brown jelly lobes on willow twigs.")
add("Leratiomyces ceres",
    ["Bright orange-red cap", "Yellow-edged white patches", "On bark mulch"],
    "Cap 2 to 5 cm", "Bark chippings and mulch",
    "A bright orange-red cap, common on bark chippings.")
add("Macrocystidia cucumis",
    ["Small, red-brown cap", "Dark velvety stem", "Smell of cucumber or fish"],
    "Cap 1 to 3 cm", "Litter, gardens and grass",
    "It smells of cucumber and fish.",
    smell="Cucumber or fish")
add("Lactarius chrysorrheus",
    ["Pinkish-orange, zoned cap", "White milk turns yellow in minutes", "Under oak"],
    "Cap 4 to 8 cm", "Soil under oak",
    "White milk that turns yellow within minutes, and it is poisonous.")
add("Lactarius aurantiacus",
    ["Bright orange, smooth cap", "Orange gills", "Cut the gills: white milk"],
    "Cap 3 to 6 cm", "Soil under broadleaf and conifer trees",
    "A small, bright orange milkcap.")
add("Hygrocybe intermedia",
    ["Orange-red, fibrous cap", "Long, fibrous stem", "In grass"],
    "Cap 2 to 7 cm", "Old grassland",
    "A fibrous orange-red waxcap with a long stem.")
add("Mycena crocata",
    ["Grey-brown bell cap", "Stem leaks orange juice when damaged", "On beech litter"],
    "Cap 1 to 3 cm", "Dead beech wood and litter",
    "The stem leaks saffron-orange juice when it is damaged.")
add("Russula rosea",
    ["Rosy-red cap", "Hard flesh", "White to cream gills"],
    "Cap 4 to 10 cm", "Soil in woods",
    "A hard, rosy-pink russula. Many pink russulas look alike.")
add("Suillus granulatus",
    ["Slimy, tawny cap", "Pores weep milky droplets when young", "No ring"],
    "Cap 4 to 10 cm", "Soil under pine",
    "Young pores weep milky droplets.")
add("Agrocybe pediades",
    ["Small, smooth, yellow-tan cap", "Slender stem", "In grass"],
    "Cap 1 to 4 cm", "Grass and hedge verges",
    "Many small brown mushrooms look alike, and some are deadly.")
add("Mycena capillaris",
    ["Tiny white-grey bell", "Hair-thin stem", "On fallen beech nutshells"],
    "Cap 0.3 to 1 cm", "Fallen beech nutshells and litter",
    "Tiny bells on hair-thin stems, on fallen beech nutshells.")
add("Russula heterophylla",
    ["Greasy green cap", "Crowded, often forked gills", "White stem"],
    "Cap 5 to 10 cm", "Soil in broadleaf woods",
    "A greasy green cap with crowded, forked gills.")
add("Lactarius hepaticus",
    ["Liver-brown cap", "Cut the gills: white milk that yellows", "Under pine"],
    "Cap 3 to 6 cm", "Soil under pine",
    "A liver-brown cap under pine, with milk that turns yellow.")
add("Clavulinopsis laeticolor",
    ["Golden-orange, slim club", "Often wavy or flattened", "In grass"],
    "3 to 8 cm tall", "Old grassland",
    "A slim golden-orange club, often wavy.")
add("Phellinus igniarius",
    ["Hard, hoof-shaped", "Grey-black, cracked top", "Rusty-brown pores underneath"],
    "Brackets 5 to 20 cm", "Living willow trunks",
    "Hard, hoof-shaped and grey-black, found on willow.")
add("Hypholoma capnoides",
    ["Tan to orange-tan caps in clusters", "Grey-lilac gills, not greenish", "On conifer stumps"],
    "Cap 3 to 7 cm", "Conifer stumps and dead wood",
    "Tan clusters on conifer stumps. Poisonous sulphur tuft has greener gills.")
add("Russula densifolia",
    ["Dark brown, flat cap", "Very crowded white gills", "Gills bruise red, then black"],
    "Cap 8 to 15 cm", "Soil in broadleaf and conifer woods",
    "Crowded white gills that bruise red and then black.")
add("Mycena stylobates",
    ["Tiny, pale, grooved cap", "Stem stands on a flat disc", "Fine hairs on the stem"],
    "Cap 0.5 to 1 cm", "Leaf litter and twigs",
    "A tiny bonnet standing on a flat disc at its base.")
add("Trametes ochracea",
    ["Zoned buff, ochre and brown", "Pale pore surface", "On dead hardwood"],
    "Brackets 2 to 8 cm", "Dead hardwood",
    "Zoned in ochre and brown, with a pale pore surface.")
add("Caloboletus radicans",
    ["Pale grey-buff cap", "Yellow pores that stain blue", "Rooting stem base"],
    "Cap 6 to 20 cm", "Soil under broadleaf trees",
    "A pale grey cap, yellow pores that stain blue, and a rooting stem.")
add("Lepiota castanea",
    ["Small chestnut-brown scales", "Faint ring zone on the stem", "Small cap"],
    "Cap 2 to 4 cm", "Soil in broadleaf woods",
    "Small and chestnut-brown, but deadly.")


# ---- Batch 10: remaining species with seasons, part 5 (Liberty cap and Wavy cap left out on purpose) ----
add("Rhizomarasmius setosus",
    ["Tiny pale parachute", "Dark, bristly stem", "On fallen beech leaves"],
    "Cap 0.5 to 1.5 cm", "Fallen beech leaves",
    "A tiny parachute on fallen beech leaves, with a dark, bristly stem.")
add("Lycoperdon lividum",
    ["Small, pear-shaped, pale puffball", "Fine grains or short spines", "In dry grass"],
    "2 to 4 cm tall", "Dry grassland",
    "A small, pear-shaped puffball of dry grassland.")
add("Pseudoboletus parasiticus",
    ["Small, olive-yellow cap", "Yellow pores", "Grows on earthballs"],
    "Cap 2 to 6 cm", "On common earthball",
    "It grows only on earthballs.")
add("Coprinellus domesticus",
    ["Buff cap with fine granules", "Clusters on rotting wood", "Orange felty mat at the base"],
    "Cap 2 to 6 cm", "Rotting wood and stumps",
    "It often sits on an orange, felty mat of threads.")
add("Lepista sordida",
    ["Small, dull lilac-brown cap", "Thin, flexible cap", "On lawns and compost"],
    "Cap 3 to 6 cm", "Lawns, compost and disturbed ground",
    "Small, dull and lilac-brown. Deadly webcaps can look similar.")
add("Russula velenovskyi",
    ["Coppery-red cap with a paler centre", "Cream-yellow gills", "White stem"],
    "Cap 4 to 9 cm", "Soil under broadleaf and conifer trees",
    "A coppery-red cap with cream-yellow gills.")
add("Hygrocybe splendidissima",
    ["Bright scarlet cap", "Waxy and slightly slippery", "Stout stem"],
    "Cap 3 to 8 cm", "Old grassland",
    "A bright scarlet waxcap, a sign of old grassland.")
add("Hydnum rufescens",
    ["Small orange-buff cap", "Spines, not gills, underneath", "Spines run down the stem"],
    "Cap 2 to 6 cm", "Soil in broadleaf and conifer woods",
    "Spines instead of gills, under a small terracotta cap.")
add("Resupinatus applicatus",
    ["Tiny smoky-grey cups", "Stuck on their side to wood", "In groups on damp wood"],
    "Cups 0.5 to 1 cm", "Damp dead wood",
    "Tiny smoky-grey cups stuck to damp, dead wood.")
add("Craterellus cornucopioides",
    ["Black-grey trumpet", "Wavy rim", "Hollow all the way down"],
    "Cap 3 to 8 cm", "Leaf litter, esp. under beech",
    "A black-grey trumpet that is hollow all the way down.")
add("Tricholoma saponaceum",
    ["Grey-green to brown cap, variable", "Flesh reddens at the stem base", "Smell of soap"],
    "Cap 4 to 10 cm", "Soil under broadleaf and conifer trees",
    "It smells of soap, and it can upset the stomach.",
    smell="Soap")
add("Roridomyces roridus",
    ["Tiny white-grey bell", "Slimy stem with droplets", "On damp dead wood"],
    "Cap 0.3 to 1 cm", "Damp dead twigs and wood",
    "A tiny bonnet with a slimy, droplet-covered stem.")
add("Coprinopsis nivea",
    ["Snow-white, powdery cap", "Slender stem", "On dung"],
    "Cap 1 to 3 cm", "Dung and manured grass",
    "A snow-white, powdery cap on dung.")
add("Crucibulum laeve",
    ["Tiny yellow-orange cup", "Pale, egg-like discs inside", "On twigs and wood chips"],
    "Cup 0.5 to 1 cm", "Twigs, wood chips and woody litter",
    "Tiny cups holding pale, egg-like discs, like bird's nests.")
add("Geastrum fimbriatum",
    ["Star-shaped outer rays", "Round, stalkless spore ball", "Opens from a buried egg"],
    "4 to 6 cm across", "Leaf litter in woods",
    "A star that opens round a stalkless spore ball.")
add("Morchella esculenta",
    ["Honeycomb cap", "Hollow all the way down", "Cap joined to the stem"],
    "4 to 12 cm tall", "Rich soil, woodland edges and gardens",
    "A hollow honeycomb. False morels are poisonous and look similar.")
add("Clathrus archeri",
    ["Red arms from a white egg", "Slimy tips", "Smell of rotting meat"],
    "5 to 12 cm tall", "Wood chips, gardens and woods",
    "Red arms burst from a white egg, with a foul, rotting-meat smell.",
    smell="Rotting meat")
add("Amanita virosa",
    ["All white", "White gills and a ring", "Sack-like cup at the base"],
    "Cap 5 to 10 cm", "Soil in broadleaf woods",
    "Deadly. Pure white, and easily mistaken for other white mushrooms.")
add("Cortinarius rubellus",
    ["Orange-brown cap with a pointed bump", "Rust-coloured gills", "Yellow bands on the stem"],
    "Cap 3 to 8 cm", "Moss and soil under conifers",
    "Deadly, and symptoms can be delayed by days.")
add("Hericium erinaceus",
    ["White clump of long, soft spines", "Hangs from a hardwood trunk", "Scarce in the UK"],
    "10 to 25 cm across", "Wounds on living and dead hardwood",
    "A white cascade of long, soft spines on a hardwood trunk.")
add("Pholiotina rugosa",
    ["Small pale brown cone cap", "Ring on the stem", "In grass"],
    "Cap 1 to 3 cm", "Grass and lawns",
    "Small, brown and deadly, with a ring on the stem.")
add("Cortinarius orellanus",
    ["Orange-red, fine-scaly cap", "Rust-coloured gills", "Faint cobweb veil"],
    "Cap 3 to 8 cm", "Soil in broadleaf and conifer woods",
    "Deadly, with delayed symptoms that can strike days later.")
add("Clitocybe dealbata",
    ["Small, white, dusty cap", "Gills run down the stem", "Grows in rings on lawns"],
    "Cap 2 to 4 cm", "Lawns and short grass",
    "A small white funnel in lawn rings, and it is poisonous.")
add("Bisporella citrina",
    ["Tiny lemon-yellow discs", "In dense masses", "On dead wood"],
    "Discs 1 to 3 mm", "Dead hardwood",
    "Tiny lemon-yellow discs, in masses on dead wood.")
add("Bulgaria inquinans",
    ["Black, rubbery buttons", "Top is flat and shiny", "On fallen oak branches"],
    "Buttons 1 to 4 cm", "Fallen oak branches",
    "Black rubbery buttons on fallen oak branches.")
add("Cordyceps militaris",
    ["Orange-red club", "Rough, dotted tip", "Rises from a buried insect"],
    "2 to 6 cm tall", "Soil, from buried insect pupae",
    "It grows from a buried caterpillar or pupa.")
add("Entoloma sinuatum",
    ["Large, pale, satiny cap", "Pink gills", "Mealy smell"],
    "Cap 5 to 15 cm", "Soil in broadleaf woods",
    "Pale and large, with pink gills. A well-known cause of poisoning.")
add("Helvella crispa",
    ["Cream, saddle-shaped cap", "Wavy and irregular", "Deeply ribbed stem"],
    "4 to 10 cm tall", "Soil in woods and verges",
    "A wavy cream saddle on a deeply ribbed stem. Toxic when raw.")
add("Inocybe erubescens",
    ["White to cream cap that stains red", "Often appears in spring", "Fibrous, silky cap"],
    "Cap 3 to 8 cm", "Soil under broadleaf trees",
    "Deadly, and it fruits in spring, when it can be mistaken for St George's mushroom.")
add("Leotia lubrica",
    ["Slimy, olive-yellow head", "Slender yellow stem", "In groups"],
    "3 to 6 cm tall", "Soil and moss in woods",
    "Small, slimy, jelly-like heads on slender stems, in groups.")
add("Sarcoscypha austriaca",
    ["Bright scarlet cup", "Pale outside", "On fallen sticks"],
    "Cup 2 to 5 cm", "Fallen hardwood sticks",
    "Bright scarlet cups on fallen sticks in late winter.")


# ---- Batch 11: tiger tricholoma (no season yet, only 4 UK records, but it is a poisonous look-alike worth a note) ----
add("Tricholoma pardinum",
    ["Large, pale grey cap with dark scales", "Thick white stem", "White gills that can yellow"],
    "Cap 6 to 15 cm", "Soil under beech and conifers",
    "Poisonous, and easily mistaken for the grey knight.")


out = Path(__file__).resolve().parent / "quick_notes.json"
out.write_text(json.dumps(N, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"Wrote {len(N)} entries to {out}")
