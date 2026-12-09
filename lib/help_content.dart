import 'shroom_art.dart';

/// One thing explained: a word or an answer choice, with an optional drawing.
class HelpItem {
  const HelpItem(this.label, this.text, [this.art]);

  final String label;
  final String text;
  final Art? art;
}

/// The help for one question in "What could this be?".
class HelpInfo {
  const HelpInfo(this.title, this.intro, [this.items = const []]);

  final String title;
  final String intro;
  final List<HelpItem> items;
}

/// Plain-words help for each question step. Draft, written from general
/// knowledge, and not yet checked by an expert.
HelpInfo helpFor(String step) => switch (step) {
      'where' => const HelpInfo(
          'Where are you?',
          'Fungi are fussy about where they grow, so this one answer removes '
              'a lot of species. Pick the closest match to where you are '
              'standing.',
          [
            HelpItem('Broadleaf woodland',
                'Oak, beech, birch, hazel and other trees that drop their leaves.'),
            HelpItem('Conifer woodland',
                'Pine, spruce, larch and other evergreens with needles.'),
            HelpItem('Grassland',
                'Lawns, pasture, meadows and parkland with short grass.'),
            HelpItem('Heath and moor',
                'Open ground with heather, bracken, gorse or rough grass.'),
            HelpItem('Garden or park',
                'Beds, mulch, lawns and planted trees around buildings.'),
            HelpItem('Hedgerow or verge',
                'Field edges, hedges and roadsides.'),
            HelpItem('Coast and dunes',
                'Sand dunes, sea grass and open coastal ground.'),
            HelpItem('Wetland',
                'Boggy ground, marsh and the wet edges of ponds and streams.'),
          ],
        ),
      'when' => const HelpInfo(
          'When are you looking?',
          'This month uses the seasons in this app. Species with no dates yet '
              'always stay in the list. If the weather has been odd, or you '
              'are not sure, choose Any time.',
        ),
      'shape' => const HelpInfo(
          'What shape is it?',
          'Pick the group that looks closest. If you are unsure, skip this '
              'one and let the other answers do the narrowing.',
          [
            HelpItem('Cap and stem',
                'The classic mushroom or toadstool: a cap on a stem, with '
                    'gills, pores or spines underneath.',
                Art.anatomy),
            HelpItem('Brackets and crusts',
                'Tough or leathery shelves sticking out of wood, or flat '
                    'crusts spread across it.'),
            HelpItem('Clubs, corals and tooth fungi',
                'Upright clubs, branching corals, or ones with small hanging '
                    'spines instead of gills.'),
            HelpItem('Puffballs, stinkhorns and earthstars',
                'Round or egg-shaped balls, odd-looking stalks, or star '
                    'shapes. The spores are inside.'),
            HelpItem('Cup fungi and morels',
                'Cups, discs, saddles, or caps with a honeycomb of pits.'),
            HelpItem('Jelly fungi',
                'Soft, wobbly, rubbery blobs or ears, mostly on wood.'),
            HelpItem('Other (crusts, spot and cinder fungi)',
                'Black spots on leaves, hard black cinders, crusts and '
                    'sticks.'),
          ],
        ),
      'cap' => const HelpInfo(
          'What shape is the cap?',
          'Many caps start rounded and flatten out as they age, so pick every '
              'shape that fits what you can see.',
          [
            HelpItem('Domed', 'Rounded, like a bun or an umbrella.', Art.capDomed),
            HelpItem('Flat', 'Level, or only slightly rounded on top.', Art.capFlat),
            HelpItem('Funnel or dished',
                'Dips in the middle, like a bowl or a funnel.', Art.capFunnel),
            HelpItem('Bell or cone',
                'Narrow and tall, rising to a point like a bell or a party hat.',
                Art.capBell),
            HelpItem('Bump in the middle',
                'A raised knob in the centre. It is called an umbo.',
                Art.capBump),
          ],
        ),
      'col' => const HelpInfo(
          'What colour is the top?',
          'Look at the top of the cap in daylight. Colour changes with age, '
              'weather and how wet it is, and wet caps look darker. Pick every '
              'colour that fits, and skip it if you cannot decide.',
        ),
      'under' => const HelpInfo(
          'What is underneath?',
          'Look under the cap or the bracket. A low photo from the side or '
              'from underneath shows it well, so you do not need to pick '
              'anything.',
          [
            HelpItem('Gills (thin blades)',
                'Thin blades fanning out from the stem, like the pages of a '
                    'book.',
                Art.underGills),
            HelpItem('Pores (a spongy layer)',
                'A layer of tiny holes, like a sponge. Boletes and many '
                    'brackets have these.',
                Art.underPores),
            HelpItem('Spines or teeth',
                'Small hanging spikes or teeth instead of blades.',
                Art.underSpines),
            HelpItem('Veins or ridges',
                'Blunt, branching folds that look a bit like gills but are '
                    'not sharp blades. Chanterelles are an example.',
                Art.underVeins),
            HelpItem('Smooth, or nothing',
                'No gills or holes at all: puffballs, jellies, cups, crusts '
                    'and most clubs.',
                Art.underSmooth),
          ],
        ),
      'gills' => const HelpInfo(
          'What colour are the gills?',
          'Young gills are often paler and darken as the spores ripen. Pick '
              'every colour you can see, and add the paler colour if the '
              'gills have clearly changed.',
        ),
      'attach' => const HelpInfo(
          'How do the gills meet the stem?',
          'Look at the gills from the side, close to the stem. A photo taken '
              'low down helps. If you cannot tell, skip it.',
          [
            HelpItem('Run down the stem',
                'The gills carry on down the stem, a bit like a funnel.',
                Art.attachRun),
            HelpItem('Join the stem',
                'The gills touch the stem, either squarely or with a small '
                    'notch.',
                Art.attachJoin),
            HelpItem('Stop short of the stem',
                'There is a clear gap between the gills and the stem. These '
                    'are called free gills.',
                Art.attachFree),
          ],
        ),
      'ring' => const HelpInfo(
          'Is there a ring on the stem?',
          'A ring is a skirt or collar left on the stem when a thin veil '
              'under the young cap tore away. It can be thin, slide down the '
              'stem, or fall off completely, so a missing ring does not prove '
              'there never was one.',
          [
            HelpItem('Has a ring', 'A skirt or collar around the stem.',
                Art.ringYes),
            HelpItem('No ring', 'The stem is plain and smooth.', Art.ringNo),
          ],
        ),
      'cup' => const HelpInfo(
          'Is there a sack, cup or bulb at the base?',
          'Some mushrooms grow out of a sack, cup or bulb at the base, left '
              'over from an egg-like first stage. It can be hidden under soil '
              'or leaf litter, and some deadly species have one, so it '
              'matters. Photograph, do not pick. If you cannot see the base, '
              'skip this question. That is a real answer.',
          [
            HelpItem('Yes', 'A sack, cup or bulb around the base of the stem.',
                Art.cupYes),
            HelpItem('No', 'The stem simply goes into the ground.', Art.cupNo),
          ],
        ),
      'size' => const HelpInfo(
          'How wide is it?',
          'Measure across the widest part of the cap. For puffballs, brackets, '
              'jelly fungi and crusts, measure the whole fruiting body. Young '
              'and old ones differ, so pick every size that could fit.',
          [
            HelpItem('Small', 'Under 3 cm. About a 2p coin or less.',
                Art.sizeS),
            HelpItem('Medium',
                '3 to 8 cm. Bigger than a coin, up to about the width of '
                    'your fist.',
                Art.sizeM),
            HelpItem('Large',
                '8 to 15 cm. Wider than your fist, up to about a CD.',
                Art.sizeL),
            HelpItem('Very large',
                'Over 15 cm. Wider than a CD, as big as a side plate or more.',
                Art.sizeX),
          ],
        ),
      'change' => const HelpInfo(
          'Does it change colour when scratched or cut?',
          'Many fungi stain a particular colour where the flesh is bruised, '
              'and it can tell look-alikes apart. A fingernail scratch on the '
              'stem or under the cap is enough, then wait a minute or two. '
              'The change can be slow or faint, so skip if you are not sure. '
              'Please do not pick one just to test it.',
          [
            HelpItem('No change', 'The flesh stays the same colour.',
                Art.stainNone),
            HelpItem('Turns yellow',
                'A bright yellow stain. Some mushrooms do this slowly, and '
                    'it can be strongest at the base of the stem.',
                Art.stainYellow),
            HelpItem('Turns red, pink or orange',
                'A blush of red or pink, sometimes after a few minutes. '
                    'Some also bleed a red or orange juice.',
                Art.stainRed),
            HelpItem('Turns blue or green',
                'A blue or blue-green stain, often on pores or the cut '
                    'flesh.',
                Art.stainBlue),
            HelpItem('Turns brown or black',
                'The scratch darkens to brown, or goes black over time.',
                Art.stainBrown),
          ],
        ),
      'smell' => const HelpInfo(
          'What does it smell like?',
          'Give it one gentle sniff, ideally of the gills or a broken edge. '
              'Never taste it, and wash your hands afterwards. Noses differ '
              'and smells fade or grow stronger with age, so skip if you are '
              'not sure.',
          [
            HelpItem('Little or none, or pleasantly mushroomy',
                'The ordinary smell of a mushroom, or hardly anything.'),
            HelpItem('Sweet, fruity, aniseed or almond',
                'Apricot, aniseed, almond, coconut or a sweet perfume.'),
            HelpItem('Mealy or radish',
                'Like fresh flour or cucumber, or the sharp bite of a '
                    'radish.'),
            HelpItem('Unpleasant',
                'Coal gas, soap, rotten cabbage, rubber, fish or something '
                    'chemical.'),
          ],
        ),
      'spore' => const HelpInfo(
          'What colour is the spore print?',
          'Spores fall from the gills or pores as a fine powder. Their colour '
              'is one of the most reliable clues there is, but it takes a '
              'cap home for a few hours. If you have not done one, skip this '
              'question. A spore print never makes a mushroom safe to eat.',
          [
            HelpItem('White or cream', 'A pale print, easiest to see on dark '
                'paper.'),
            HelpItem('Pink or salmon', 'A soft pink or flesh colour.'),
            HelpItem('Brown, rusty or olive',
                'Anything from tan to rusty orange-brown to olive.'),
            HelpItem('Purple-brown or black',
                'Dark, easiest to see on white paper.'),
            HelpItem('How to take a spore print',
                'Only do this where picking is allowed, never on nature '
                    'reserves or protected sites, and wash your hands after.',
                Art.sporePrint),
            HelpItem('1. Choose a mature cap',
                'Gills or pores open and a little dusty, not rotten.'),
            HelpItem('2. Cut off the stem',
                'Trim it level with the underside so the cap lies flat.'),
            HelpItem('3. Lay it gills down',
                'On paper that is half white and half black, such as white '
                    'paper with a strip of dark card.'),
            HelpItem('4. Cover it and wait',
                'A bowl over the top keeps the air still. Leave it for 2 to '
                    '6 hours, or overnight.'),
            HelpItem('5. Lift and read the colour',
                'Raise the cap slowly. Pale prints show on the dark half, '
                    'dark ones on the white half. Note the colour, then '
                    'bin or compost the cap. Do not eat it.'),
          ],
        ),
      _ => const HelpInfo(
          'What is it growing on?',
          'Look at what is directly under or around it.',
          [
            HelpItem('Wood',
                'Logs, stumps, branches, or buried roots and wood.'),
            HelpItem('Soil or leaf litter',
                'Bare ground, moss, or fallen leaves and needles.'),
            HelpItem('Grass', 'Lawns, meadows and short turf.'),
            HelpItem('Dung or compost',
                'Animal droppings, manure, compost or mulch heaps.'),
          ],
        ),
    };

/// Mushroom words, for the glossary. Draft, from general knowledge.
const glossary = <HelpItem>[
  HelpItem('Cap', 'The top part. Also called the pileus.', Art.anatomy),
  HelpItem('Gills', 'Thin blades under the cap where the spores are made.',
      Art.underGills),
  HelpItem('Pores',
      'Tiny holes in a spongy layer under the cap. Boletes and many brackets.',
      Art.underPores),
  HelpItem('Spines', 'Small hanging teeth under the cap instead of gills.',
      Art.underSpines),
  HelpItem('Veins', 'Blunt, branching ridges under the cap, not true gills.',
      Art.underVeins),
  HelpItem('Stem', 'The stalk holding the cap up. Also called the stipe.'),
  HelpItem('Ring',
      'A skirt or collar on the stem, left when a veil tore. Also called an '
          'annulus.',
      Art.ringYes),
  HelpItem('Volva',
      'A sack or cup around the base, left from the egg-like first stage.',
      Art.cupYes),
  HelpItem('Bulb', 'A swollen, rounded base to the stem.'),
  HelpItem('Umbo', 'A raised knob in the middle of the cap.', Art.capBump),
  HelpItem('Veil',
      'A thin covering that protects young gills. It tears as the cap opens, '
          'and leaves a ring or scraps behind.'),
  HelpItem('Cortina',
      'A fine, cobweb-like veil, typical of webcaps. It leaves wispy threads '
          'on the stem.'),
  HelpItem('Decurrent gills', 'Gills that run down the stem.', Art.attachRun),
  HelpItem('Adnate gills', 'Gills that join the stem squarely.', Art.attachJoin),
  HelpItem('Free gills', 'Gills that stop short of the stem.', Art.attachFree),
  HelpItem('Bolete',
      'A fleshy mushroom with pores, not gills, under the cap.'),
  HelpItem('Bracket',
      'A tough or leathery shelf growing out of wood, usually with pores '
          'underneath.'),
  HelpItem('Crust', 'A flat fungus spread across the surface of wood.'),
  HelpItem('Spore print',
      'The colour of the spores, found by leaving a cap gills down on paper '
          'for a few hours. See the help on the spore print question.',
      Art.sporePrint),
  HelpItem('Staining',
      'A colour change in the flesh when it is bruised, scratched or cut.',
      Art.stainYellow),
  HelpItem('Fruiting body',
      'The part you see above ground. The main fungus is a network of fine '
          'threads hidden in the soil or wood.'),
  HelpItem('Mycelium',
      'The network of fine threads that is the main body of a fungus.'),
  HelpItem('Spores',
      'The tiny seeds of a fungus, made on the gills, pores or spines.'),
  HelpItem('Mycorrhizal',
      'Growing in partnership with a living tree, joined to its roots. Many '
          'woodland mushrooms do this, which is why they stay near particular '
          'trees.'),
];
