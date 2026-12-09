import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../habitats.dart';
import '../models.dart';
import '../motion.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'help_screens.dart';
import 'species_screen.dart';

/// One answer to pick from: the code stored in the data and the words shown.
class _Opt {
  const _Opt(this.code, this.label, [this.swatch]);

  final String code;
  final String label;
  final List<Color>? swatch;
}

const _capOpts = [
  _Opt('D', 'Domed'),
  _Opt('F', 'Flat'),
  _Opt('U', 'Funnel or dished'),
  _Opt('B', 'Bell or cone'),
  _Opt('M', 'Bump in the middle'),
];

const _colOpts = [
  _Opt('W', 'White or cream', [Color(0xFFF3EBD8)]),
  _Opt('Y', 'Yellow', [Color(0xFFE6C84A)]),
  _Opt('O', 'Orange', [Color(0xFFE08A2E)]),
  _Opt('R', 'Red or pink', [Color(0xFFD0524A)]),
  _Opt('N', 'Brown or tan', [Color(0xFF9B7653)]),
  _Opt('G', 'Grey or black', [Color(0xFF6E706B)]),
  _Opt('X', 'Purple, blue or green',
      [Color(0xFF7C6BA8), Color(0xFF4F8F9A), Color(0xFF6FA06A)]),
];

const _underOpts = [
  _Opt('G', 'Gills (thin blades)'),
  _Opt('P', 'Pores (a spongy layer)'),
  _Opt('S', 'Spines or teeth'),
  _Opt('V', 'Veins or ridges'),
  _Opt('-', 'Smooth, or nothing'),
];

const _gillOpts = [
  _Opt('W', 'White or cream', [Color(0xFFF3EBD8)]),
  _Opt('Y', 'Yellow or orange', [Color(0xFFE6B04A)]),
  _Opt('P', 'Pink or red', [Color(0xFFD98A8A)]),
  _Opt('N', 'Brown or rusty', [Color(0xFF9B6A43)]),
  _Opt('D', 'Dark (purple or black)', [Color(0xFF4A3A4F)]),
];

const _attachOpts = [
  _Opt('R', 'Run down the stem'),
  _Opt('J', 'Join the stem'),
  _Opt('F', 'Stop short of the stem'),
];

const _onOpts = [
  _Opt('W', 'Wood'),
  _Opt('S', 'Soil or leaf litter'),
  _Opt('L', 'Grass'),
  _Opt('D', 'Dung or compost'),
];

const _sizeOpts = [
  _Opt('S', 'Small (under 3 cm)'),
  _Opt('M', 'Medium (3 to 8 cm)'),
  _Opt('L', 'Large (8 to 15 cm)'),
  _Opt('X', 'Very large (over 15 cm)'),
];

const _sporeOpts = [
  _Opt('W', 'White or cream', [Color(0xFFF3EBD8)]),
  _Opt('P', 'Pink or salmon', [Color(0xFFE2A495)]),
  _Opt('N', 'Brown, rusty or olive', [Color(0xFF9B6A43)]),
  _Opt('D', 'Purple-brown or black', [Color(0xFF3F3340)]),
];

const _changeOpts = [
  _Opt('N', 'No change'),
  _Opt('Y', 'Turns yellow', [Color(0xFFE3C21F)]),
  _Opt('R', 'Turns red, pink or orange', [Color(0xFFD0453B)]),
  _Opt('B', 'Turns blue or green', [Color(0xFF3B86B8)]),
  _Opt('K', 'Turns brown or black', [Color(0xFF6B4A2E)]),
];

const _smellOpts = [
  _Opt('N', 'Little or none, or pleasantly mushroomy'),
  _Opt('S', 'Sweet, fruity, aniseed or almond'),
  _Opt('M', 'Mealy (flour or cucumber) or radish'),
  _Opt('U', 'Unpleasant (gas, soap, rotten, rubbery)'),
];

/// "What could this be?" A few taps narrow the list. It never names one answer.
///
/// It uses only the app's own draft data: where you are, the broad shape, the
/// month and, if you add them, what the cap, gills and stem look like. No
/// camera and no guessing. A species whose clues are unknown is never ruled out.
class IdentifyScreen extends ConsumerStatefulWidget {
  const IdentifyScreen({super.key});

  @override
  ConsumerState<IdentifyScreen> createState() => _IdentifyScreenState();
}

class _IdentifyScreenState extends ConsumerState<IdentifyScreen> {
  String _habitat = '';
  String _group = '';
  bool _thisMonth = true;
  bool _showAll = false;
  int _i = 0; // which question we are on; past the last one means results

  // Optional look-and-feel clues. Several picks in one question mean "any of".
  final Map<String, Set<String>> _sel = {
    'cap': <String>{},
    'col': <String>{},
    'under': <String>{},
    'gills': <String>{},
    'attach': <String>{},
    'on': <String>{},
    'size': <String>{},
    'spore': <String>{},
    'change': <String>{},
    'smell': <String>{},
  };
  // Set once you ask for the extra clues, so the main questions stay short.
  bool _extras = false;
  String _ring = ''; // '', '1' or '0'
  String _cup = '';

  static const _cap = 24;

  /// The questions currently being asked. Answers to a question that has
  /// dropped out (say a cap shape, after switching to puffballs) are kept in
  /// case you switch back, but are ignored by the filter and the count.
  Set<String> _active = {};

  int get _clues =>
      _sel.entries
          .where((e) => e.value.isNotEmpty && _active.contains(e.key))
          .length +
      (_ring.isEmpty || !_active.contains('ring') ? 0 : 1) +
      (_cup.isEmpty || !_active.contains('cup') ? 0 : 1);

  bool get _anyChoice =>
      _habitat.isNotEmpty || _group.isNotEmpty || !_thisMonth || _clues > 0;

  /// Cap, ring and base clues only make sense for cap-and-stem fungi.
  bool get _capQuestions => _group.isEmpty || _group == 'Cap and stem';

  int _rank(String hazard) => switch (hazard) {
        'Deadly' => 0,
        'Poisonous' => 1,
        'Caution' => 2,
        'Controlled substance' => 3,
        _ => 4,
      };

  /// Habitat, shape and month. These are the "where and when" answers.
  bool _passesBasics(Species s, int month) {
    if (_habitat.isNotEmpty &&
        s.habitats.isNotEmpty &&
        !s.habitats.contains(_habitat)) {
      return false;
    }
    if (_group.isNotEmpty && s.group != _group) return false;
    // A species with no dates yet stays in, so a dangerous one never drops out.
    if (_thisMonth && s.months.isNotEmpty && !s.months.contains(month)) {
      return false;
    }
    return true;
  }

  /// The optional look-and-feel clues. Unknown clues never rule a species out.
  bool _passesTraits(Species s) {
    final t = s.traits;
    if (t == null) return true;
    final capStem = s.group == 'Cap and stem';
    final hasGills = t.under.contains('G');

    bool pick(String key, Set<String> have, {bool applicable = true}) {
      final sel = _sel[key]!;
      if (sel.isEmpty || !_active.contains(key)) return true;
      if (!applicable) return false;
      if (have.isEmpty) return true;
      return have.any(sel.contains);
    }

    bool flag(String step, String want, String have) {
      if (want.isEmpty || !_active.contains(step)) return true;
      if (!capStem) return false;
      if (have == '?') return true;
      return have == want;
    }

    return pick('cap', t.cap, applicable: capStem) &&
        pick('col', t.col) &&
        pick('under', t.under.isEmpty ? const {'-'} : t.under) &&
        pick('gills', t.gills, applicable: hasGills) &&
        pick('attach', t.attach, applicable: hasGills && capStem) &&
        pick('on', t.on) &&
        pick('size', t.size) &&
        pick('spore', t.spore, applicable: capStem) &&
        pick('change', t.change) &&
        pick('smell', t.smell) &&
        flag('ring', _ring, t.ring) &&
        flag('cup', _cup, t.cup);
  }

  int _byDanger(Species a, Species b, int month) {
    final h = _rank(a.hazard).compareTo(_rank(b.hazard));
    if (h != 0) return h;
    final p = (b.peak.contains(month) ? 1 : 0)
        .compareTo(a.peak.contains(month) ? 1 : 0);
    if (p != 0) return p;
    return a.common.compareTo(b.common);
  }

  void _toggle(String key, String code) => setState(() {
        final set = _sel[key]!;
        if (!set.remove(code)) set.add(code);
        _showAll = false;
      });

  Timer? _auto;

  @override
  void dispose() {
    _auto?.cancel();
    super.dispose();
  }

  /// Applies a one-answer choice and, when something was picked (not
  /// un-picked), moves on to the next question after a short pause so the tap
  /// is seen first.
  void _pick(String step, VoidCallback apply, {required bool advance}) {
    setState(() {
      apply();
      _showAll = false;
    });
    _auto?.cancel();
    if (!advance) return;
    _auto = Timer(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      final steps = _steps;
      if (_i < steps.length && steps[_i] == step) {
        _go(_editing ? steps.length : _i + 1);
      }
    });
  }

  void _reset() => setState(() {
        _habitat = '';
        _group = '';
        _thisMonth = true;
        _showAll = false;
        for (final s in _sel.values) {
          s.clear();
        }
        _ring = '';
        _cup = '';
        _extras = false;
        _i = 0;
        _editing = false;
      });

  Widget _chips(String key, List<_Opt> opts) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final o in opts)
            _Pick(
              label: o.label,
              swatch: o.swatch,
              selected: _sel[key]!.contains(o.code),
              onTap: () => _toggle(key, o.code),
            ),
        ],
      );

  Widget _yesNo({
    required String step,
    required String value,
    required String yes,
    required String no,
    required ValueChanged<String> onChanged,
  }) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _Pick(
            label: yes,
            selected: value == '1',
            onTap: () {
              final sel = value != '1';
              _pick(step, () => onChanged(sel ? '1' : ''), advance: sel);
            },
          ),
          _Pick(
            label: no,
            selected: value == '0',
            onTap: () {
              final sel = value != '0';
              _pick(step, () => onChanged(sel ? '0' : ''), advance: sel);
            },
          ),
        ],
      );

  /// The main questions, in order. Some only appear after earlier answers.
  List<String> get _coreSteps {
    final gillsMatter =
        _sel['under']!.isEmpty || _sel['under']!.contains('G');
    return [
      'where',
      'when',
      'shape',
      if (_capQuestions) 'cap',
      'col',
      'under',
      if (gillsMatter) 'gills',
      if (gillsMatter && _capQuestions) 'attach',
      if (_capQuestions) 'ring',
      if (_capQuestions) 'cup',
      'on',
    ];
  }

  /// Optional extra clues, asked only after "Add more clues". The spore print
  /// is last because it takes hours.
  List<String> get _extraSteps {
    final poreOrGill = _sel['under']!.isEmpty ||
        _sel['under']!.contains('G') ||
        _sel['under']!.contains('P');
    return [
      'size',
      'change',
      'smell',
      if (_capQuestions && poreOrGill) 'spore',
    ];
  }

  List<String> get _steps => [..._coreSteps, if (_extras) ..._extraSteps];

  /// Moves on to the extra clues from the results.
  void _addExtras() {
    final first = _coreSteps.length;
    setState(() {
      _extras = true;
      _editing = false;
    });
    _go(first);
  }

  /// True while changing one answer from the results, so the next tap or
  /// Next goes straight back to the results instead of through the rest.
  bool _editing = false;

  void _go(int i) {
    _auto?.cancel();
    setState(() {
      if (i >= _steps.length) _editing = false;
      _i = i < 0 ? 0 : i;
      _showAll = false;
    });
  }

  bool _answered(String step) => switch (step) {
        'where' => _habitat.isNotEmpty,
        'when' => true,
        'shape' => _group.isNotEmpty,
        'ring' => _ring.isNotEmpty,
        'cup' => _cup.isNotEmpty,
        _ => _sel[step]!.isNotEmpty,
      };

  String _join(String key, List<_Opt> opts) => [
        for (final o in opts)
          if (_sel[key]!.contains(o.code)) o.label.toLowerCase(),
      ].join(' or ');

  /// A short label for an answer, shown as a tappable chip on the results.
  String? _answerLabel(String step, int month) => switch (step) {
        'where' => _habitat.isEmpty ? null : _habitat,
        'when' => _thisMonth ? 'This month (${monthFull[month - 1]})' : 'Any time',
        'shape' => _group.isEmpty ? null : _group,
        'cap' => _sel['cap']!.isEmpty ? null : 'Cap: ${_join('cap', _capOpts)}',
        'col' => _sel['col']!.isEmpty ? null : 'Top: ${_join('col', _colOpts)}',
        'under' =>
          _sel['under']!.isEmpty ? null : 'Under: ${_join('under', _underOpts)}',
        'gills' =>
          _sel['gills']!.isEmpty ? null : 'Gills: ${_join('gills', _gillOpts)}',
        'attach' => _sel['attach']!.isEmpty
            ? null
            : 'Gills ${_join('attach', _attachOpts)}',
        'ring' => _ring.isEmpty ? null : (_ring == '1' ? 'Has a ring' : 'No ring'),
        'cup' => _cup.isEmpty
            ? null
            : (_cup == '1' ? 'Sack, cup or bulb at base' : 'No cup at base'),
        'on' => _sel['on']!.isEmpty ? null : 'On: ${_join('on', _onOpts)}',
        'size' => _sel['size']!.isEmpty ? null : 'Size: ${_join('size', _sizeOpts)}',
        'spore' => _sel['spore']!.isEmpty
            ? null
            : 'Spore print: ${_join('spore', _sporeOpts)}',
        'change' => _sel['change']!.isEmpty
            ? null
            : 'Colour change: ${_join('change', _changeOpts)}',
        'smell' =>
          _sel['smell']!.isEmpty ? null : 'Smell: ${_join('smell', _smellOpts)}',
        _ => null,
      };

  String _question(String step) => switch (step) {
        'where' => 'Where are you?',
        'when' => 'When are you looking?',
        'shape' => 'What shape is it?',
        'cap' => 'What shape is the cap?',
        'col' => 'What colour is the top?',
        'under' => 'What is underneath?',
        'gills' => 'What colour are the gills?',
        'attach' => 'How do the gills meet the stem?',
        'ring' => 'Is there a ring on the stem?',
        'cup' => 'Is there a sack, cup or bulb at the base?',
        'size' => 'How wide is it?',
        'change' => 'Does it change colour when scratched or cut?',
        'smell' => 'What does it smell like?',
        'spore' => 'What colour is the spore print?',
        _ => 'What is it growing on?',
      };

  String? _hint(String step) => switch (step) {
        'where' => 'Tap the nearest match and it moves on, or skip.',
        'shape' => 'Tap the group that looks closest and it moves on.',
        'cap' || 'col' || 'gills' || 'attach' || 'on' =>
          'Pick every one that fits. Colours and shapes change with age.',
        'under' => 'Look under the cap. Pick every one that fits.',
        'ring' => 'Tap one and it moves on. Rings can fall off or be missed, so skip if unsure.',
        'cup' => 'Tap one and it moves on. The base may be hidden below the soil, so photograph first.',
        'when' => 'Tap one to move on.',
        'size' => 'Measure across the widest part. Pick every size that could fit.',
        'change' =>
          'A fingernail scratch on the stem or under the cap is enough. Wait a minute or two. Skip if unsure.',
        'smell' =>
          'A gentle sniff only. Never taste it, and wash your hands after. Smell is personal, so skip if unsure.',
        'spore' =>
          'Needs the cap taken home for a few hours. Tap the ? for how. Skip this if you have not done one.',
        _ => null,
      };

  Widget _stepBody(String step, int month) {
    switch (step) {
      case 'where':
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final h in habitats)
              _Pick(
                label: h,
                icon: habitatIcon(h),
                selected: _habitat == h,
                onTap: () {
                  final sel = _habitat != h;
                  _pick('where', () => _habitat = sel ? h : '', advance: sel);
                },
              ),
          ],
        );
      case 'when':
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Pick(
              label: 'This month (${monthFull[month - 1]})',
              icon: Icons.calendar_month_outlined,
              selected: _thisMonth,
              onTap: () => _pick('when', () => _thisMonth = true, advance: true),
            ),
            _Pick(
              label: 'Any time',
              selected: !_thisMonth,
              onTap: () => _pick('when', () => _thisMonth = false, advance: true),
            ),
          ],
        );
      case 'shape':
        final groups = <String>{
          for (final s in ref.read(speciesProvider).valueOrNull ?? const <Species>[])
            s.group,
        }.toList()
          ..sort();
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final g in groups)
              _Pick(
                label: g,
                selected: _group == g,
                onTap: () {
                  final sel = _group != g;
                  _pick('shape', () => _group = sel ? g : '', advance: sel);
                },
              ),
          ],
        );
      case 'cap':
        return _chips('cap', _capOpts);
      case 'col':
        return _chips('col', _colOpts);
      case 'under':
        return _chips('under', _underOpts);
      case 'gills':
        return _chips('gills', _gillOpts);
      case 'attach':
        return _chips('attach', _attachOpts);
      case 'ring':
        return _yesNo(
          step: 'ring',
          value: _ring,
          yes: 'Has a ring',
          no: 'No ring',
          onChanged: (v) => _ring = v,
        );
      case 'cup':
        return _yesNo(
          step: 'cup',
          value: _cup,
          yes: 'Yes',
          no: 'No',
          onChanged: (v) => _cup = v,
        );
      case 'size':
        return _chips('size', _sizeOpts);
      case 'change':
        return _chips('change', _changeOpts);
      case 'smell':
        return _chips('smell', _smellOpts);
      case 'spore':
        return _chips('spore', _sporeOpts);
      default:
        return _chips('on', _onOpts);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(speciesProvider);
    final month = DateTime.now().month;
    final steps = _steps;
    _active = steps.toSet();
    final idx = _i > steps.length ? steps.length : _i;
    final onResults = idx >= steps.length;

    return PopScope(
      // Back steps to the previous question; from the first it leaves.
      canPop: idx == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(idx - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          // A close button that always leaves, from any question or the
          // results, back to the screen you came from. Back steps through the
          // questions instead.
          leading: IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text('What could this be?',
              style: serif(TextStyle(color: scheme.primary, fontSize: 20))),
          actions: [
            if (_anyChoice || onResults)
              TextButton(onPressed: _reset, child: const Text('Start again')),
          ],
        ),
        body: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) =>
              Center(child: Text('Could not load the species list.\n$e')),
          data: (all) {
            final basics = all.where((s) => _passesBasics(s, month)).toList();
            final matches = basics.where(_passesTraits).toList()
              ..sort((a, b) => _byDanger(a, b, month));

            if (onResults) {
              return _results(all, basics, matches, steps, month);
            }

            final step = steps[idx];
            final last = idx == steps.length - 1;
            final animate = animationsOn(context, ref);
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                              end: (idx + 1) / (steps.length + 1)),
                          duration: animate
                              ? const Duration(milliseconds: 300)
                              : Duration.zero,
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) => LinearProgressIndicator(
                            value: v,
                            minHeight: 8,
                            backgroundColor: scheme.surfaceContainerHighest,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        idx >= _coreSteps.length
                            ? 'Extra clue ${idx - _coreSteps.length + 1} of '
                                '${steps.length - _coreSteps.length}'
                            : 'Question ${idx + 1} of ${_coreSteps.length}',
                        style: text.labelMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: animate
                        ? const Duration(milliseconds: 220)
                        : Duration.zero,
                    child: SingleChildScrollView(
                      key: ValueKey(step),
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(_question(step),
                                    style: serif(text.headlineSmall)),
                              ),
                              IconButton(
                                tooltip: 'Help with this question',
                                icon: Icon(Icons.help_outline_rounded,
                                    color: scheme.primary),
                                onPressed: () =>
                                    showQuestionHelp(context, step),
                              ),
                            ],
                          ),
                          if (_hint(step) != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _hint(step)!,
                              style: text.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          _stepBody(step, month),
                        ],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: scheme.outlineVariant),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            matches.length == 1
                                ? '1 could fit'
                                : '${matches.length} could fit',
                            style: text.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                        if (idx > 0)
                          TextButton(
                            onPressed: () => _go(idx - 1),
                            child: const Text('Back'),
                          ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () =>
                              _go(_editing ? steps.length : idx + 1),
                          child: Text(last || _editing
                              ? 'See results'
                              : (_answered(step) ? 'Next' : 'Skip')),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _results(
    List<Species> all,
    List<Species> basics,
    List<Species> matches,
    List<String> steps,
    int month,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Deadly species the optional clues ruled out. Clues can be wrong, so they
    // are listed again, collapsed, to be double-checked.
    final ruledOut = _clues == 0
        ? <Species>[]
        : (basics
            .where((s) => s.hazard == 'Deadly' && !_passesTraits(s))
            .toList()
          ..sort((a, b) => a.common.compareTo(b.common)));
    // Deadly species the where, when or shape answers dropped. Seasons and
    // habitats in this draft can be wrong, and a deadly one can turn up out of
    // season, so these are never silently hidden.
    final outsideAnswers = all
        .where((s) => s.hazard == 'Deadly' && !_passesBasics(s, month))
        .toList()
      ..sort((a, b) => a.common.compareTo(b.common));
    final risky = matches
        .where((s) => s.hazard == 'Deadly' || s.hazard == 'Poisonous')
        .length;
    final shown = _showAll ? matches : matches.take(_cap).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        Text('Your answers', style: text.titleSmall),
        const SizedBox(height: 4),
        Text(
          'Tap one to change it.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (var n = 0; n < steps.length; n++)
              if (_answerLabel(steps[n], month) != null)
                ActionChip(
                  label: Text(_answerLabel(steps[n], month)!),
                  onPressed: () {
                    _editing = true;
                    _go(n);
                  },
                ),
          ],
        ),
        const SizedBox(height: 20),
        _Summary(count: matches.length, risky: risky),
        if (!_extras) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _addExtras,
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('Narrow it down with extra clues'),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              'Size, colour change, smell and spore print. All optional.',
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (matches.isEmpty)
          Text(
            'Nothing in this draft list fits. That does not mean it is safe. '
            'It may be dangerous, or simply not in this app yet. Try '
            'changing an answer, or leave it where it is.',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          )
        else ...[
          for (final s in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SpeciesRow(species: s, month: month),
            ),
          if (!_showAll && matches.length > _cap)
            Center(
              child: TextButton(
                onPressed: () => setState(() => _showAll = true),
                child: Text('Show all ${matches.length}'),
              ),
            ),
        ],
        if (ruledOut.isNotEmpty) ...[
          const SizedBox(height: 10),
          _RuledOut(
            species: ruledOut,
            month: month,
            title: ruledOut.length == 1
                ? '1 deadly species was ruled out by your clues'
                : '${ruledOut.length} deadly species were ruled out by your '
                    'clues',
            note: 'Clues are easy to get wrong. Check these before you '
                'decide.',
          ),
        ],
        if (outsideAnswers.isNotEmpty) ...[
          const SizedBox(height: 10),
          _RuledOut(
            species: outsideAnswers,
            month: month,
            title: outsideAnswers.length == 1
                ? '1 deadly species is outside your answers'
                : '${outsideAnswers.length} deadly species are outside your '
                    'answers',
            note: 'Out of season or another habitat or shape in this draft '
                'list. Dates can be wrong. Check these too.',
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'Photograph, do not pick. If you are not sure, leave it where it '
          'is.',
          style: text.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 12),
        const DisclaimerLine(),
      ],
    );
  }
}

/// Deadly species the answers or clues left out, kept one tap away in case an
/// answer was wrong. These are the ones that matter most.
class _RuledOut extends StatelessWidget {
  const _RuledOut({
    required this.species,
    required this.month,
    required this.title,
    required this.note,
  });

  final List<Species> species;
  final int month;
  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final red = hazardColor('Deadly', Theme.of(context).brightness,
        highContrast: isHighContrast(context));
    return Material(
      color: red.withAlpha(18),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: red.withAlpha(110)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          leading: Icon(Icons.warning_amber_rounded, color: red),
          title: Text(title, style: text.titleSmall),
          subtitle: Text(
            note,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          children: [
            for (final s in species)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SpeciesRow(species: s, month: month),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.swatch,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  /// One or more colours drawn as a small dot, for colour answers.
  final List<Color>? swatch;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(Icons.check_rounded, size: 18, color: fg),
                )
              else if (swatch != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: swatch!.first,
                      gradient: swatch!.length > 1
                          ? LinearGradient(colors: swatch!)
                          : null,
                      border: Border.all(color: scheme.outline, width: 1),
                    ),
                  ),
                )
              else if (icon != null)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(icon, size: 18, color: scheme.primary),
                ),
              Flexible(
                child: Text(label,
                    style: TextStyle(
                        color: fg, fontWeight: FontWeight.w600, fontSize: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.count, required this.risky});

  final int count;
  final int risky;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final red = hazardColor('Deadly', Theme.of(context).brightness,
        highContrast: isHighContrast(context));
    final many = count > 12;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              count == 0
                  ? 'No matches'
                  : count == 1
                      ? '1 could fit'
                      : '$count could fit',
              style: serif(text.titleLarge),
            ),
            if (risky > 0) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 18, color: red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      risky == 1
                          ? '1 of them is labelled Deadly or Poisonous. '
                              'Dangerous ones are listed first.'
                          : '$risky of them are labelled Deadly or Poisonous. '
                              'Dangerous ones are listed first.',
                      style: text.bodyMedium?.copyWith(height: 1.35),
                    ),
                  ),
                ],
              ),
            ],
            if (many) ...[
              const SizedBox(height: 6),
              Text(
                'That is a lot. Pick another choice above, or look closer '
                'at the gills or pores, the stem and the base.',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A species as a tappable row: picture, name, hazard label and, when the
/// species is at its best in [month], a note saying so.
class SpeciesRow extends StatelessWidget {
  const SpeciesRow({
    super.key,
    required this.species,
    required this.month,
    this.tagPrefix = 'id',
    this.peakLabel = 'Peak now',
  });

  final Species species;
  final int month;
  final String tagPrefix;
  final String peakLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final peakNow = species.peak.contains(month);
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => openSpecies(context, species, '$tagPrefix-${species.id}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: SpeciesImage(species, radius: 10),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(species.common, style: serif(text.titleMedium)),
                    Text(
                      species.scientific,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (species.hazard.isNotEmpty || peakNow) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          HazardBadge(species.hazard),
                          if (peakNow)
                            Text(peakLabel,
                                style: text.labelSmall
                                    ?.copyWith(color: scheme.primary)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
