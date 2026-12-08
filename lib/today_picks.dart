import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';

/// One suggestion on the Today page.
class TodayPick {
  const TodayPick(this.species, {required this.seasonKnown});

  final Species species;

  /// False when the species has no recorded months yet. It is shown as a
  /// gentle extra, never as "in season".
  final bool seasonKnown;
}

/// Counts taps on "Show different ones", so the suggestions can be reshuffled.
class TodayShuffleNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void next() => state = state + 1;
}

final todayShuffleProvider =
    NotifierProvider<TodayShuffleNotifier, int>(TodayShuffleNotifier.new);

/// A steady pseudo-random number in 0..1 for this species and seed. Because it
/// only depends on the two, marking one species as found never reshuffles the
/// rest. Kept to small numbers so it behaves the same in the browser.
double _unit(int seed, String id) {
  var h = 0;
  for (final c in id.codeUnits) {
    h = (h * 31 + c) % 100003;
  }
  final x = math.sin(seed * 12.9898 + h * 78.233) * 43758.5453;
  return x - x.floorToDouble();
}

/// Chooses up to [count] species for the Today page.
///
/// Order of preference, with a weighted shuffle inside each step:
/// - With a habitat chosen: in season and living there, then not-yet-dated
///   species living there, then in season elsewhere, then the rest.
/// - Without one: in season, then not-yet-dated species.
/// Deadly and controlled-substance species are never suggested here.
/// Species already found come last. Beginner-friendly and well recorded
/// species are more likely to come up, but nothing is fixed: the day and the
/// shuffle button change the picks.
List<TodayPick> pickToday({
  required List<Species> all,
  required int month,
  required Set<String> found,
  required String habitat,
  required int seed,
  int count = 3,
}) {
  double weight(Species s) {
    final records = 1 + math.log(s.records + 1) / math.ln10 / 2; // about 1..3.3
    return (s.beginner ? 2.5 : 1.0) * records;
  }

  // Weighted random order: a bigger weight tends to come earlier.
  double key(Species s) {
    final u = math.max(0.0001, _unit(seed, s.id));
    return math.pow(u, 1 / weight(s)).toDouble();
  }

  int tier(Species s, bool known) {
    final here = habitat.isNotEmpty && s.habitats.contains(habitat);
    if (habitat.isEmpty) return known ? 0 : 1;
    if (known) return here ? 0 : 2;
    return here ? 1 : 3;
  }

  final fresh = <_Candidate>[];
  final seen = <_Candidate>[];
  for (final s in all) {
    final known = s.inSeason(month);
    final undated = s.months.isEmpty;
    if (!known && !undated) continue; // known to be out of season
    // The most dangerous species stay in the Checklist, but are never offered
    // as a casual "worth looking for".
    if (s.hazard == 'Deadly' || s.hazard == 'Controlled substance') continue;
    final c = _Candidate(s, known, tier(s, known), key(s));
    (found.contains(s.id) ? seen : fresh).add(c);
  }

  int byRank(_Candidate a, _Candidate b) {
    if (a.tier != b.tier) return a.tier - b.tier;
    return b.key.compareTo(a.key);
  }

  fresh.sort(byRank);
  seen.sort(byRank);
  final ordered = [...fresh, ...seen.where((c) => c.known)];
  return [
    for (final c in ordered.take(count)) TodayPick(c.species, seasonKnown: c.known),
  ];
}

class _Candidate {
  const _Candidate(this.species, this.known, this.tier, this.key);

  final Species species;
  final bool known;
  final int tier;
  final double key;
}
