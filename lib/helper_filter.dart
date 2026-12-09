import 'models.dart';

/// Habitat, shape and month: the "where and when" answers of the helper.
///
/// A species with no habitat tags or no dates yet stays in, so a dangerous one
/// never drops out just because its draft data is thin.
bool passesBasics(
  Species s, {
  required String habitat,
  required String group,
  required bool thisMonth,
  required int month,
}) {
  if (habitat.isNotEmpty &&
      s.habitats.isNotEmpty &&
      !s.habitats.contains(habitat)) {
    return false;
  }
  if (group.isNotEmpty && s.group != group) return false;
  if (thisMonth && s.months.isNotEmpty && !s.months.contains(month)) {
    return false;
  }
  return true;
}

/// How the helper sorts every species once the answers are in.
///
/// The safety rule: a deadly species is never silently dropped. Each one is in
/// exactly one of [matches], [ruledOut] (removed by an optional clue) or
/// [outsideAnswers] (removed by where, when or shape).
class HelperSplit {
  const HelperSplit({
    required this.basics,
    required this.matches,
    required this.ruledOut,
    required this.outsideAnswers,
  });

  /// Passed the where, when and shape answers.
  final List<Species> basics;

  /// Passed the basics and the optional clues. Unsorted.
  final List<Species> matches;

  /// Deadly, passed the basics, failed an optional clue.
  final List<Species> ruledOut;

  /// Deadly, failed the where, when or shape answers.
  final List<Species> outsideAnswers;
}

HelperSplit splitHelperResults(
  List<Species> all, {
  required bool Function(Species) basics,
  required bool Function(Species) traits,
}) {
  int byName(Species a, Species b) => a.common.compareTo(b.common);
  final inBasics = all.where(basics).toList();
  final matches = inBasics.where(traits).toList();
  final ruledOut = inBasics
      .where((s) => s.hazard == 'Deadly' && !traits(s))
      .toList()
    ..sort(byName);
  final outside = all
      .where((s) => s.hazard == 'Deadly' && !basics(s))
      .toList()
    ..sort(byName);
  return HelperSplit(
    basics: inBasics,
    matches: matches,
    ruledOut: ruledOut,
    outsideAnswers: outside,
  );
}
