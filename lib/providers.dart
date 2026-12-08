import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// All species, loaded once from the bundled seed file (works offline).
final speciesProvider = FutureProvider<List<Species>>((ref) async {
  final raw = await rootBundle.loadString('assets/species.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return list.map(Species.fromJson).toList();
});

/// The user's finds, newest first, saved on the device.
class FindsNotifier extends AsyncNotifier<List<Find>> {
  static const _key = 'finds_v1';

  @override
  Future<List<Find>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    final finds = list.map(Find.fromJson).toList();
    finds.sort((a, b) => b.when.compareTo(a.when));
    return finds;
  }

  List<Find> get _current => state.value ?? const <Find>[];

  Future<void> _save(List<Find> finds) async {
    state = AsyncData(finds);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(finds.map((f) => f.toJson()).toList()));
  }

  /// Logs a find for [speciesId] right now. Returns it so the caller can undo.
  Future<Find> add(String speciesId, {String habitat = ''}) async {
    final now = DateTime.now();
    final find = Find(
      id: now.microsecondsSinceEpoch.toString(),
      speciesId: speciesId,
      when: now,
      habitat: habitat,
    );
    await _save([find, ..._current]);
    return find;
  }

  Future<void> setHabitat(String findId, String habitat) async {
    await _save([
      for (final f in _current) f.id == findId ? f.withHabitat(habitat) : f,
    ]);
  }

  Future<void> setPin(String findId, double? lat, double? lon) async {
    await _save([
      for (final f in _current) f.id == findId ? f.withPin(lat, lon) : f,
    ]);
  }

  Future<void> remove(String findId) async {
    await _save(_current.where((f) => f.id != findId).toList());
  }

  /// Puts a removed find back (used by Undo).
  Future<void> restore(Find find) async {
    final list = [..._current, find]..sort((a, b) => b.when.compareTo(a.when));
    await _save(list);
  }
}

final findsProvider =
    AsyncNotifierProvider<FindsNotifier, List<Find>>(FindsNotifier.new);

/// Ids of species found at least once.
final foundIdsProvider = Provider<Set<String>>((ref) {
  final finds = ref.watch(findsProvider).value ?? const <Find>[];
  return finds.map((f) => f.speciesId).toSet();
});
