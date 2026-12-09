class PhotoInfo {
  const PhotoInfo({
    required this.file,
    required this.credit,
    required this.licence,
    required this.source,
  });

  final String file; // asset path, e.g. assets/photos/amanita-muscaria-1.jpg
  final String credit;
  final String licence;
  final String source;

  factory PhotoInfo.fromJson(Map<String, dynamic> j) => PhotoInfo(
        file: j['file'] as String,
        credit: (j['credit'] as String?) ?? '',
        licence: (j['licence'] as String?) ?? '',
        source: (j['source'] as String?) ?? '',
      );
}

/// A short label and value, such as Size: Cap 5 to 10 cm.
class QuickFact {
  const QuickFact(this.label, this.value);

  final String label;
  final String value;
}

/// What a species looks like, as short codes. Draft, from general knowledge.
/// Empty lists mean "not applicable or unknown", and an unsure ring or cup
/// ('?') never rules a species out. See tool/data/make_traits.py for the codes.
class Traits {
  const Traits({
    this.cap = const {},
    this.col = const {},
    this.under = const {},
    this.gills = const {},
    this.attach = const {},
    this.ring = '?',
    this.cup = '?',
    this.on = const {},
    this.size = const {},
    this.spore = const {},
    this.change = const {},
    this.smell = const {},
  });

  final Set<String> cap;
  final Set<String> col;
  final Set<String> under;
  final Set<String> gills;
  final Set<String> attach;
  final String ring;
  final String cup;
  final Set<String> on;

  // Extra clues. Empty means unknown, and unknown never rules a species out.
  final Set<String> size; // S under 3 cm, M 3-8, L 8-15, X over 15
  final Set<String> spore; // W white or cream, P pink, N brown, D dark
  final Set<String> change; // N none, Y yellow, R red, B blue or green, K brown or black
  final Set<String> smell; // N little or none, S sweet, M mealy, U unpleasant

  factory Traits.fromJson(Map<String, dynamic> j) {
    Set<String> set(String k) => ((j[k] as List?) ?? const []).cast<String>().toSet();
    return Traits(
      cap: set('cap'),
      col: set('col'),
      under: set('under'),
      gills: set('gills'),
      attach: set('attach'),
      ring: (j['ring'] as String?) ?? '?',
      cup: (j['cup'] as String?) ?? '?',
      on: set('on'),
      size: set('size'),
      spore: set('spore'),
      change: set('change'),
      smell: set('smell'),
    );
  }
}

class Species {
  const Species({
    required this.id,
    required this.scientific,
    required this.common,
    required this.group,
    required this.records,
    required this.beginner,
    required this.hazard,
    required this.note,
    required this.status,
    required this.features,
    required this.lookalikes,
    required this.months,
    required this.peak,
    required this.habitat,
    required this.trees,
    required this.frequency,
    required this.photos,
    this.habitats = const [],
    this.spot = const [],
    this.facts = const [],
    this.hook = '',
    this.seasonThin = false,
    this.traits,
  });

  final String id;
  final String scientific;
  final String common;
  final String group;
  final int records;
  final bool beginner;
  final String hazard; // '', 'Deadly', 'Poisonous', 'Caution', 'Controlled substance'
  final String note;
  final String status;
  final String features;
  final String lookalikes;
  final List<int> months;
  final List<int> peak;
  final String habitat;
  final String trees;
  final String frequency;
  final List<PhotoInfo> photos;
  final List<String> habitats; // draft habitat tags, names from habitats.dart
  final List<String> spot; // three short recognition clues (draft)
  final List<QuickFact> facts; // size, grows on, smell (draft)
  final String hook; // one memorable line

  /// True when the season comes from only a few UK records, so it is a rough guide.
  final bool seasonThin;

  /// Look-and-feel clues for the "What could this be?" helper. Null if unknown.
  final Traits? traits;

  bool get hasDetail => features.isNotEmpty;

  bool get hasQuickNotes => spot.isNotEmpty || hook.isNotEmpty;

  PhotoInfo? get photo => photos.isEmpty ? null : photos.first;

  bool inSeason(int month) => months.contains(month);

  factory Species.fromJson(Map<String, dynamic> j) => Species(
        id: j['id'] as String,
        scientific: j['scientific'] as String,
        common: j['common'] as String,
        group: j['group'] as String,
        records: (j['records'] as num).toInt(),
        beginner: j['beginner'] as bool,
        hazard: j['hazard'] as String,
        note: j['note'] as String,
        status: j['status'] as String,
        features: j['features'] as String,
        lookalikes: j['lookalikes'] as String,
        months: (j['months'] as List).cast<int>(),
        peak: (j['peak'] as List).cast<int>(),
        habitat: j['habitat'] as String,
        trees: j['trees'] as String,
        frequency: j['frequency'] as String,
        habitats: ((j['habitats'] as List?) ?? const []).cast<String>(),
        spot: ((j['spot'] as List?) ?? const []).cast<String>(),
        facts: ((j['facts'] as List?) ?? const [])
            .map((f) => QuickFact((f as List)[0] as String, f[1] as String))
            .toList(),
        hook: (j['hook'] as String?) ?? '',
        seasonThin: (j['seasonThin'] as bool?) ?? false,
        traits: j['traits'] == null
            ? null
            : Traits.fromJson(j['traits'] as Map<String, dynamic>),
        photos: ((j['photos'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map(PhotoInfo.fromJson)
            .toList(),
      );
}

class Find {
  const Find({
    required this.id,
    required this.speciesId,
    required this.when,
    this.habitat = '',
    this.lat,
    this.lon,
  });

  final String id;
  final String speciesId;
  final DateTime when;
  final String habitat; // '' when not noted
  final double? lat; // null when no pin has been placed
  final double? lon;

  bool get hasPin => lat != null && lon != null;

  Find withHabitat(String h) => Find(
      id: id, speciesId: speciesId, when: when, habitat: h, lat: lat, lon: lon);

  Find withPin(double? newLat, double? newLon) => Find(
      id: id,
      speciesId: speciesId,
      when: when,
      habitat: habitat,
      lat: newLat,
      lon: newLon);

  Map<String, dynamic> toJson() => {
        'id': id,
        'speciesId': speciesId,
        'when': when.toIso8601String(),
        'habitat': habitat,
        if (lat != null) 'lat': lat,
        if (lon != null) 'lon': lon,
      };

  factory Find.fromJson(Map<String, dynamic> j) => Find(
        id: j['id'] as String,
        speciesId: j['speciesId'] as String,
        when: DateTime.parse(j['when'] as String),
        habitat: (j['habitat'] as String?) ?? '',
        lat: (j['lat'] as num?)?.toDouble(),
        lon: (j['lon'] as num?)?.toDouble(),
      );
}
