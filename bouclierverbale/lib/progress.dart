import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'scenarios.dart';

abstract class ProgressStore {
  Future<String?> read();
  Future<void> write(String value);
}

class LocalProgressStore implements ProgressStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static const _key = 'bouclier_verbal_progress_v1';

  @override
  Future<String?> read() => _preferences.getString(_key);

  @override
  Future<void> write(String value) => _preferences.setString(_key, value);
}

class ProgressController extends ChangeNotifier {
  ProgressController(this._store);

  final ProgressStore _store;
  Set<String> _completed = {};
  Set<String> _favorites = {};
  bool _busy = false;
  bool _disposed = false;

  bool get busy => _busy;
  bool isCompleted(String id) => _completed.contains(id);
  bool isFavorite(String id) => _favorites.contains(id);
  int get score => modules
      .expand((module) => module.scenarios)
      .where((scenario) => isCompleted(scenario.id))
      .length;

  int scoreFor(TrainingModule module) =>
      module.scenarios.where((scenario) => isCompleted(scenario.id)).length;

  Future<void> load() async {
    final value = await _store.read();
    if (value == null) return;
    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic> ||
        decoded['completed'] is! List ||
        decoded['favorites'] is! List ||
        !(decoded['completed'] as List).every((item) => item is String) ||
        !(decoded['favorites'] as List).every((item) => item is String)) {
      throw const FormatException('Données de progression invalides');
    }
    _completed = (decoded['completed'] as List).cast<String>().toSet();
    _favorites = (decoded['favorites'] as List).cast<String>().toSet();
    if (!_disposed) notifyListeners();
  }

  Future<void> complete(String scenarioId) async {
    if (_completed.contains(scenarioId)) return;
    await _save({..._completed, scenarioId}, _favorites);
  }

  Future<void> toggleFavorite(String id) async {
    final favorites = {..._favorites};
    if (!favorites.remove(id)) favorites.add(id);
    await _save(_completed, favorites);
  }

  Future<void> _save(Set<String> completed, Set<String> favorites) async {
    if (_busy) throw StateError('Une sauvegarde est déjà en cours.');
    _busy = true;
    if (!_disposed) notifyListeners();
    try {
      await _store.write(
        jsonEncode({
          'completed': completed.toList(),
          'favorites': favorites.toList(),
        }),
      );
      _completed = completed;
      _favorites = favorites;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

String scenarioFavoriteId(Scenario scenario) => 'scenario:${scenario.id}';
String phraseFavoriteId(UsefulPhrase phrase) => 'phrase:${phrase.id}';
