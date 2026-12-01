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
  Map<String, String> _notes = {};
  bool _busy = false;
  bool _disposed = false;

  bool get busy => _busy;
  bool isCompleted(String id) => _completed.contains(id);
  bool isFavorite(String id) => _favorites.contains(id);
  String? noteFor(String id) => _notes[id];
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
        (decoded.containsKey('notes') &&
            (decoded['notes'] is! Map ||
                !(decoded['notes'] as Map).entries.every(
                  (entry) => entry.key is String && entry.value is String,
                ))) ||
        !(decoded['completed'] as List).every((item) => item is String) ||
        !(decoded['favorites'] as List).every((item) => item is String)) {
      throw const FormatException('Données de progression invalides');
    }
    _completed = (decoded['completed'] as List).cast<String>().toSet();
    _favorites = (decoded['favorites'] as List).cast<String>().toSet();
    _notes = decoded.containsKey('notes')
        ? Map<String, String>.from(decoded['notes'] as Map)
        : {};
    if (!_disposed) notifyListeners();
  }

  Future<void> complete(String scenarioId) async {
    if (_completed.contains(scenarioId)) return;
    await _save({..._completed, scenarioId}, _favorites, _notes);
  }

  Future<void> toggleFavorite(String id) async {
    final favorites = {..._favorites};
    if (!favorites.remove(id)) favorites.add(id);
    await _save(_completed, favorites, _notes);
  }

  Future<void> saveNote(String scenarioId, String text) async {
    if (text.trim().isEmpty) {
      throw ArgumentError('La confidence ne peut pas être vide.');
    }
    await _save(_completed, _favorites, {..._notes, scenarioId: text});
  }

  Future<void> deleteNote(String scenarioId) async {
    final notes = {..._notes}..remove(scenarioId);
    await _save(_completed, _favorites, notes);
  }

  Future<void> _save(
    Set<String> completed,
    Set<String> favorites,
    Map<String, String> notes,
  ) async {
    if (_busy) throw StateError('Une sauvegarde est déjà en cours.');
    _busy = true;
    if (!_disposed) notifyListeners();
    try {
      await _store.write(
        jsonEncode({
          'completed': completed.toList(),
          'favorites': favorites.toList(),
          'notes': notes,
        }),
      );
      _completed = completed;
      _favorites = favorites;
      _notes = notes;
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
