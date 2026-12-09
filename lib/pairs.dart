import 'models.dart';

/// Two species that people often mix up, and what separates them.
///
/// Draft and unreviewed, like everything else in the app. The clues are a
/// starting point, never proof.
class LookalikePair {
  const LookalikePair(this.a, this.b, this.title, this.howToTell);

  /// Species ids (the slugged scientific names).
  final String a;
  final String b;
  final String title;
  final String howToTell;
}

const lookalikePairs = <LookalikePair>[
  LookalikePair(
    'amanita-virosa',
    'agaricus-campestris',
    'Destroying angel or field mushroom',
    'The destroying angel is pure white all over, its gills stay white, and it '
        'stands in a sack-like cup at the base. Field mushrooms have gills that '
        'turn pink and then dark brown, and no cup. Always check the base of '
        'the stem, which is easy to miss if it is left in the ground.',
  ),
  LookalikePair(
    'amanita-phalloides',
    'amanita-citrina',
    'Death cap or false death cap',
    'The death cap has an olive-green to bronze cap, white gills, a ring and a '
        'sack-like cup at the base. The false death cap is paler, lemon-yellow '
        'to whitish, with a rimmed bulb at the base and a smell of raw potato. '
        'Both carry warnings, and the death cap is deadly.',
  ),
  LookalikePair(
    'amanita-pantherina',
    'amanita-rubescens',
    'Panther cap or blusher',
    'The blusher\'s flesh turns pink to red where it is cut or damaged, and the '
        'ring has fine grooves on top. The panther cap\'s flesh stays white, its '
        'warts are bright white, and its ring is smooth.',
  ),
  LookalikePair(
    'agaricus-xanthodermus',
    'agaricus-arvensis',
    'Yellow stainer or horse mushroom',
    'The yellow stainer turns bright chrome-yellow at the stem base when cut, '
        'and smells of ink or disinfectant. The horse mushroom smells of '
        'aniseed. Smells and stains can be hard to judge, so never rely on one '
        'clue.',
  ),
  LookalikePair(
    'pholiotina-rugosa',
    'conocybe-tenera',
    'Fool\'s conecap or brown dunce cap',
    'The fool\'s conecap usually has a ring on the stem, though it can drop '
        'off. The brown dunce cap usually has none. Both are small, brown and '
        'grow in grass, and other look-alikes exist. Small brown mushrooms in '
        'grass cannot be told apart reliably in the field.',
  ),
  LookalikePair(
    'tricholoma-pardinum',
    'tricholoma-terreum',
    'Tiger tricholoma or grey knight',
    'The tiger tricholoma is bigger and sturdier, with coarse dark scales on a '
        'pale cap. The grey knight is plainer, with fine grey fibres. They are '
        'in the same group and can grow in similar places.',
  ),
  LookalikePair(
    'hypholoma-fasciculare',
    'hypholoma-lateritium',
    'Sulphur tuft or brick tuft',
    'Sulphur tuft has a sulphur-yellow cap and gills that age to olive-green. '
        'Brick tuft has a brick-red middle and gills that age to purple-brown. '
        'Both grow in clusters on wood.',
  ),
  LookalikePair(
    'cantharellus-cibarius',
    'hygrophoropsis-aurantiaca',
    'Chanterelle or false chanterelle',
    'The chanterelle has blunt, forked ridges that run down the stem, an '
        'apricot smell and pale flesh. The false chanterelle has true, thin, '
        'crowded gills, a deeper orange colour and a soft rim that rolls in.',
  ),
  LookalikePair(
    'cortinarius-rubellus',
    'cantharellus-cibarius',
    'Deadly webcap or chanterelle',
    'The deadly webcap has a dull orange-brown cap with a pointed bump, true '
        'rusty-brown gills, a cobweb veil when young and yellow bands on the '
        'stem. The chanterelle is apricot-yellow with ridges, not gills, and no '
        'veil. Webcap poisoning can show up days later.',
  ),
  LookalikePair(
    'entoloma-sinuatum',
    'calocybe-gambosa',
    'Livid pinkgill or St George\'s mushroom',
    'The livid pinkgill\'s gills turn pink with age, and it appears in late '
        'summer and autumn. St George\'s mushroom has crowded gills that stay '
        'white to cream, and appears in spring. Both smell of meal.',
  ),
  LookalikePair(
    'inocybe-erubescens',
    'calocybe-gambosa',
    'Deadly fibrecap or St George\'s mushroom',
    'The deadly fibrecap has a fibrous cap that stains red with age or '
        'handling, and its gills turn brown. St George\'s mushroom stays white '
        'to cream. Both appear in spring.',
  ),
  LookalikePair(
    'clitocybe-dealbata',
    'marasmius-oreades',
    'Ivory funnel or fairy ring champignon',
    'Both grow in rings in short grass. The ivory funnel is white, funnel-'
        'shaped when older, with gills that run down the stem. The fairy ring '
        'champignon is buff with a small bump, has widely spaced gills that do '
        'not run down, and a tough, springy stem.',
  ),
  LookalikePair(
    'galerina-marginata',
    'kuehneromyces-mutabilis',
    'Funeral bell or sheathed woodtuft',
    'Both grow in clusters on wood. The funeral bell has a smooth, silky stem '
        'with a thin ring. The sheathed woodtuft has a scaly stem below the '
        'ring and a cap that fades paler as it dries. The funeral bell is '
        'deadly.',
  ),
];

/// The pairs a species is part of.
List<LookalikePair> pairsFor(String speciesId) => [
      for (final p in lookalikePairs)
        if (p.a == speciesId || p.b == speciesId) p,
    ];

/// The other species in [pair], seen from [speciesId].
String otherInPair(LookalikePair pair, String speciesId) =>
    pair.a == speciesId ? pair.b : pair.a;

Species? findSpecies(List<Species> all, String id) {
  for (final s in all) {
    if (s.id == id) return s;
  }
  return null;
}
