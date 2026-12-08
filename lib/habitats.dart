import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Broad habitats. Deliberately few, so picking one takes a second.
const habitats = [
  'Broadleaf woodland',
  'Conifer woodland',
  'Grassland',
  'Heath and moor',
  'Garden or park',
  'Hedgerow or verge',
  'Coast and dunes',
  'Wetland',
];

IconData habitatIcon(String h) => switch (h) {
      'Broadleaf woodland' => Icons.park_outlined,
      'Conifer woodland' => Icons.forest_outlined,
      'Grassland' => Icons.grass_rounded,
      'Heath and moor' => Icons.landscape_outlined,
      'Garden or park' => Icons.yard_outlined,
      'Hedgerow or verge' => Icons.alt_route_rounded,
      'Coast and dunes' => Icons.waves_rounded,
      'Wetland' => Icons.water_drop_outlined,
      _ => Icons.place_outlined,
    };

/// "Where are you today?" Set once, applied to every find you log after it.
/// It clears itself after 12 hours so yesterday's woods never stick.
class HabitatNowNotifier extends Notifier<String> {
  static const _key = 'habitat_now_v1';
  static const _keepFor = Duration(hours: 12);

  @override
  String build() {
    _load();
    return '';
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final at = DateTime.parse(j['at'] as String);
      if (DateTime.now().difference(at) < _keepFor) {
        state = (j['h'] as String?) ?? '';
      }
    } catch (_) {
      // A bad saved value is just ignored.
    }
  }

  Future<void> set(String habitat) async {
    state = habitat;
    final prefs = await SharedPreferences.getInstance();
    if (habitat.isEmpty) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key,
          jsonEncode({'h': habitat, 'at': DateTime.now().toIso8601String()}));
    }
  }
}

final habitatNowProvider =
    NotifierProvider<HabitatNowNotifier, String>(HabitatNowNotifier.new);

/// Bottom sheet with the habitats. Returns the pick, '' to clear it, or null
/// if the sheet was dismissed.
Future<String?> pickHabitat(BuildContext context, String current,
    {String title = 'Where are you?'}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final text = Theme.of(context).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleMedium),
              const SizedBox(height: 4),
              Text('Optional. Pick the closest.', style: text.bodySmall),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final h in habitats)
                    ChoiceChip(
                      avatar: Icon(habitatIcon(h), size: 18),
                      label: Text(h),
                      selected: h == current,
                      onSelected: (_) => Navigator.of(context).pop(h),
                    ),
                ],
              ),
              if (current.isNotEmpty) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(''),
                  child: const Text('Clear'),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
