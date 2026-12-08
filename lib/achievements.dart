import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'habitats.dart';
import 'models.dart';
import 'providers.dart';

/// One achievement. Everything is worked out from the finds list, so there is
/// nothing extra to save, and nothing can be lost or missed.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.progress,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int progress;
  final int target;

  bool get unlocked => progress >= target;
  double get ratio => (progress / target).clamp(0.0, 1.0).toDouble();
}

int _season(int month) {
  // 0 winter, 1 spring, 2 summer, 3 autumn
  if (month == 12 || month <= 2) return 0;
  if (month <= 5) return 1;
  if (month <= 8) return 2;
  return 3;
}

/// Achievements reward noticing and logging, never collecting. There is none
/// for dangerous or controlled species, and none for quantity in one outing.
List<Achievement> computeAchievements(List<Species> species, List<Find> finds) {
  final byId = {for (final s in species) s.id: s};
  final foundIds = <String>{};
  final days = <String>{};
  final seasons = <int>{};
  final yearsSeen = <int>{DateTime.now().year};
  final speciesByYear = <int, Set<String>>{};
  final speciesByHabitat = <String, Set<String>>{};
  var tagged = 0;
  var pinned = 0;
  for (final f in finds) {
    if (!byId.containsKey(f.speciesId)) continue;
    foundIds.add(f.speciesId);
    days.add('${f.when.year}-${f.when.month}-${f.when.day}');
    seasons.add(_season(f.when.month));
    if (f.hasPin) pinned++;
    if (f.habitat.isNotEmpty) {
      tagged++;
      speciesByHabitat.putIfAbsent(f.habitat, () => <String>{}).add(f.speciesId);
    }
    yearsSeen.add(f.when.year);
    speciesByYear.putIfAbsent(f.when.year, () => <String>{}).add(f.speciesId);
  }
  final yearsWithFinds =
      yearsSeen.where((y) => speciesByYear.containsKey(y)).length;
  final bestYear = speciesByYear.values.fold<int>(
      0, (best, set) => set.length > best ? set.length : best);
  final yearList = yearsSeen.toList()..sort((x, y) => y.compareTo(x));
  final found = foundIds.map((id) => byId[id]!).toList();
  final count = found.length;
  final beginnerFound = found.where((s) => s.beginner).length;
  final beginnerTotal = species.where((s) => s.beginner).length;
  final groups = found.map((s) => s.group).toSet();

  int inHabitat(List<String> names) {
    final ids = <String>{};
    for (final n in names) {
      ids.addAll(speciesByHabitat[n] ?? const <String>{});
    }
    return ids.length;
  }

  int inGroup(String name) => found.where((s) => s.group == name).length;

  Achievement a(String id, String title, String description, IconData icon,
          int progress, int target) =>
      Achievement(
        id: id,
        title: title,
        description: description,
        icon: icon,
        progress: progress,
        target: target,
      );

  return [
    a('first', 'First find', 'Log your first species.', Icons.flag_outlined,
        count, 1),
    a('ten', 'Ten species', 'Log 10 different species.',
        Icons.eco_outlined, count, 10),
    a('twentyfive', 'Twenty-five species', 'Log 25 different species.',
        Icons.spa_outlined, count, 25),
    a('fifty', 'Fifty species', 'Log 50 different species.',
        Icons.park_outlined, count, 50),
    a('hundred', 'One hundred species', 'Log 100 different species.',
        Icons.emoji_events_outlined, count, 100),
    a('twofifty', 'Two hundred and fifty', 'Log 250 different species.',
        Icons.workspace_premium_outlined, count, 250),
    if (beginnerTotal > 0) ...[
      a('beginner10', 'Starter set', 'Log 10 of the beginner picks.',
          Icons.star_outline_rounded, beginnerFound, 10),
      a('beginnerall', 'Beginner list complete',
          'Log every beginner pick.', Icons.star_rounded, beginnerFound,
          beginnerTotal),
    ],
    a('groups3', 'Three kinds', 'Log species from 3 different groups.',
        Icons.explore_outlined, groups.length, 3),
    a('groups5', 'Five kinds', 'Log species from 5 different groups.',
        Icons.travel_explore_outlined, groups.length, 5),
    a('brackets', 'Bracket spotter', 'Log 5 bracket and crust fungi.',
        Icons.layers_outlined, inGroup('Brackets and crusts'), 5),
    a('jelly', 'Jelly fungi', 'Log 3 jelly fungi.',
        Icons.water_drop_outlined, inGroup('Jelly fungi'), 3),
    a('puffballs', 'Puffballs and stinkhorns',
        'Log 3 puffballs, stinkhorns or earthstars.',
        Icons.circle_outlined,
        inGroup('Puffballs, stinkhorns and earthstars'), 3),
    a('winter', 'A winter find', 'Log something in December to February.',
        Icons.ac_unit_rounded, seasons.contains(0) ? 1 : 0, 1),
    a('spring', 'A spring find', 'Log something in March to May.',
        Icons.local_florist_outlined, seasons.contains(1) ? 1 : 0, 1),
    a('summer', 'A summer find', 'Log something in June to August.',
        Icons.wb_sunny_outlined, seasons.contains(2) ? 1 : 0, 1),
    a('autumn', 'An autumn find', 'Log something in September to November.',
        Icons.filter_vintage_outlined, seasons.contains(3) ? 1 : 0, 1),
    a('allseasons', 'All four seasons',
        'Log something in winter, spring, summer and autumn.',
        Icons.autorenew_rounded, seasons.length, 4),
    a('yearof25', 'A good year', 'Log 25 different species in one year.',
        Icons.auto_graph_rounded, bestYear, 25),
    a('twoyears', 'Back again', 'Log finds in 2 different years.',
        Icons.history_rounded, yearsWithFinds, 2),
    // A new one appears each January. Past years stay done.
    for (final y in yearList)
      a('year-$y', 'First find of $y', 'Log something in $y.',
          Icons.celebration_outlined,
          speciesByYear.containsKey(y) ? 1 : 0, 1),
    a('tagged10', 'Where you found it', 'Note the habitat on 10 finds.',
        Icons.place_outlined, tagged, 10),
    a('hab2', 'Two habitats', 'Log finds in 2 different habitats.',
        Icons.alt_route_rounded, speciesByHabitat.length, 2),
    a('hab4', 'Four habitats', 'Log finds in 4 different habitats.',
        Icons.landscape_outlined, speciesByHabitat.length, 4),
    a('hab6', 'Six habitats', 'Log finds in 6 different habitats.',
        Icons.public_rounded, speciesByHabitat.length, 6),
    a('woodland5', 'Woodland regular',
        'Log 5 species in broadleaf or conifer woodland.',
        Icons.forest_outlined,
        inHabitat(['Broadleaf woodland', 'Conifer woodland']), 5),
    a('grass3', 'Grassland eye', 'Log 3 species in grassland.',
        Icons.grass_rounded, inHabitat(['Grassland']), 3),
    a('pin1', 'First pin', 'Put a find on the map.',
        Icons.push_pin_outlined, pinned, 1),
    a('pin10', 'Ten pins', 'Put 10 finds on the map.',
        Icons.map_outlined, pinned, 10),
    a('days3', 'Out three times', 'Log finds on 3 different days.',
        Icons.calendar_month_outlined, days.length, 3),
    a('days10', 'Out ten times', 'Log finds on 10 different days.',
        Icons.event_available_outlined, days.length, 10),
  ];
}

final achievementsProvider = Provider<List<Achievement>>((ref) {
  final species = ref.watch(speciesProvider).value ?? const <Species>[];
  final finds = ref.watch(findsProvider).value ?? const <Find>[];
  return computeAchievements(species, finds);
});
