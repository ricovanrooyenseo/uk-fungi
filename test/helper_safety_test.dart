import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uk_fungi/habitats.dart';
import 'package:uk_fungi/helper_filter.dart';
import 'package:uk_fungi/models.dart';

/// Safety rules for the "What could this be?" helper.
///
/// The main one: whatever is answered, no deadly species is ever silently
/// dropped. It is either a match, or listed in a red box.
void main() {
  late List<Species> all;
  late List<Species> deadly;

  setUpAll(() {
    final raw = File('assets/species.json').readAsStringSync();
    all = (jsonDecode(raw) as List)
        .cast<Map<String, dynamic>>()
        .map(Species.fromJson)
        .toList();
    deadly = all.where((s) => s.hazard == 'Deadly').toList();
  });

  test('the draft list has its deadly species', () {
    expect(deadly.length, greaterThanOrEqualTo(8));
  });

  test('every deadly species has a description and look-alike text', () {
    for (final s in deadly) {
      expect(s.features.trim(), isNotEmpty, reason: '${s.common}: features');
      expect(s.lookalikes.trim(), isNotEmpty,
          reason: '${s.common}: look-alikes');
    }
  });

  test('no deadly species is ever dropped, whatever is answered', () {
    final groups = <String>{'', ...all.map((s) => s.group)};
    final habitatChoices = <String>['', ...habitats];

    // Optional clues, as predicates: none, everything fails, or about half.
    final traitModes = <String, bool Function(Species)>{
      'no clues': (s) => true,
      'all fail': (s) => false,
      'half fail': (s) => s.id.hashCode.isEven,
    };

    var combos = 0;
    for (final habitat in habitatChoices) {
      for (final group in groups) {
        for (final thisMonth in [true, false]) {
          for (var month = 1; month <= 12; month++) {
            for (final mode in traitModes.entries) {
              final split = splitHelperResults(
                all,
                basics: (s) => passesBasics(
                  s,
                  habitat: habitat,
                  group: group,
                  thisMonth: thisMonth,
                  month: month,
                ),
                traits: mode.value,
              );
              for (final s in deadly) {
                final places = [
                  split.matches.contains(s),
                  split.ruledOut.contains(s),
                  split.outsideAnswers.contains(s),
                ].where((x) => x).length;
                expect(
                  places,
                  1,
                  reason: '${s.common} must be in exactly one list '
                      '(habitat "$habitat", group "$group", '
                      'thisMonth $thisMonth, month $month, ${mode.key})',
                );
              }
              combos++;
            }
          }
        }
      }
    }
    expect(combos, greaterThan(1000));
  });

  test('a species with no dates or habitats is never dropped by them', () {
    for (final s in all.where((s) => s.months.isEmpty)) {
      for (var month = 1; month <= 12; month++) {
        expect(
          passesBasics(s,
              habitat: '', group: '', thisMonth: true, month: month),
          isTrue,
          reason: '${s.common} has no dates, so any month must keep it',
        );
      }
    }
    for (final s in all.where((s) => s.habitats.isEmpty)) {
      for (final h in habitats) {
        expect(
          passesBasics(s,
              habitat: h, group: '', thisMonth: false, month: 1),
          isTrue,
          reason: '${s.common} has no habitats, so any habitat must keep it',
        );
      }
    }
  });
}
