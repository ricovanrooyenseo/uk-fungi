import 'models.dart';
import 'today_picks.dart';

/// Milestones for the life list, kept in step with the achievements.
const lifeMilestones = [1, 10, 25, 50, 100, 250];

/// How far through the checklist you are, from the finds you have logged.
class LifeStats {
  const LifeStats({required this.found, required this.total, this.next});

  final int found;
  final int total;

  /// The next milestone above [found], or null when every species is logged.
  final int? next;

  int get toNext => next == null ? 0 : next! - found;

  bool get complete => total > 0 && found >= total;

  double get ratio => total == 0 ? 0 : (found / total).clamp(0.0, 1.0).toDouble();
}

LifeStats lifeStats(List<Species> all, Set<String> foundIds) {
  final found = all.where((s) => foundIds.contains(s.id)).length;
  int? next;
  for (final m in [...lifeMilestones, all.length]) {
    if (m > found) {
      next = m;
      break;
    }
  }
  return LifeStats(found: found, total: all.length, next: next);
}

/// The same three species all month, so there is a small goal that stays put
/// and can be finished. Marking one as found never reshuffles the others.
/// Deadly and controlled-substance species are never chosen.
List<Species> monthlyThree(List<Species> all, DateTime now) {
  final picks = pickToday(
    all: all,
    month: now.month,
    found: const <String>{},
    habitat: '',
    seed: (now.year - 2020) * 12 + now.month,
  );
  return [for (final p in picks) p.species];
}
