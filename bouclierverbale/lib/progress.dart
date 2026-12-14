import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'league.dart';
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

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.moduleId,
    required this.subject,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String moduleId;
  final String subject;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory JournalEntry.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['id'] is! String ||
        value['moduleId'] is! String ||
        value['subject'] is! String ||
        value['text'] is! String ||
        value['createdAt'] is! String ||
        value['updatedAt'] is! String) {
      throw const FormatException('Confidence invalide');
    }
    final createdAt = DateTime.tryParse(value['createdAt'] as String);
    final updatedAt = DateTime.tryParse(value['updatedAt'] as String);
    if ((value['id'] as String).isEmpty ||
        (value['moduleId'] as String).isEmpty ||
        (value['subject'] as String).trim().isEmpty ||
        (value['text'] as String).trim().isEmpty ||
        createdAt == null ||
        updatedAt == null) {
      throw const FormatException('Confidence invalide');
    }
    return JournalEntry(
      id: value['id'] as String,
      moduleId: value['moduleId'] as String,
      subject: value['subject'] as String,
      text: value['text'] as String,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, String> toJson() => {
    'id': id,
    'moduleId': moduleId,
    'subject': subject,
    'text': text,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };
}

class ProgressController extends ChangeNotifier {
  ProgressController(
    this._store, {
    this.duelSeconds,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const shieldGain = 20;
  static const shieldLoss = 25;

  final ProgressStore _store;
  final DateTime Function() _clock;
  final int? duelSeconds;
  int _shield = 100;
  String? _dailyKey;
  int _dailyWins = 0;
  int _dailyBonus = 0;
  Set<String> _completed = {};
  Set<String> _favorites = {};
  Map<String, String> _notes = {};
  Map<String, DateTime> _noteDates = {};
  List<JournalEntry> _journal = [];
  bool _busy = false;
  bool _disposed = false;

  bool get busy => _busy;
  int get shield => _shield;

  DailyChallenge get dailyChallenge => challengeFor(_clock());
  int get dailyWins => _dailyKey == dayKey(_clock()) ? _dailyWins : 0;
  bool get dailyDone => dailyWins >= dailyChallenge.target;
  int get points => score * pointsPerScenario + _dailyBonus;
  League get league => leagueFor(points);

  void applyDuelResult(bool success) {
    _shield = (_shield + (success ? shieldGain : -shieldLoss)).clamp(0, 100);
    if (success) {
      final today = dayKey(_clock());
      if (_dailyKey != today) {
        _dailyKey = today;
        _dailyWins = 0;
      }
      final wasDone = dailyDone;
      _dailyWins++;
      if (!wasDone && dailyDone) _dailyBonus += dailyBonusPoints;
      if (!_busy) _save().catchError((Object _) {});
    }
    if (!_disposed) notifyListeners();
  }

  bool isCompleted(String id) => _completed.contains(id);
  bool isFavorite(String id) => _favorites.contains(id);
  String? noteFor(String id) => _notes[id];
  DateTime? noteDateFor(String id) => _noteDates[id];
  List<JournalEntry> journalFor(String moduleId) =>
      List.unmodifiable(_journal.where((entry) => entry.moduleId == moduleId));
  int get score => modules
      .expand((module) => module.scenarios)
      .where((scenario) => isCompleted(scenario.id))
      .length;

  int scoreFor(TrainingModule module) =>
      module.scenarios.where((scenario) => isCompleted(scenario.id)).length;

  Future<void> load() async {
    final value = await _store.read();
    if (value == null) return;
    _apply(value);
  }

  // Sauvegarde exportable : même format que le stockage local.
  String exportData() =>
      _encode(_completed, _favorites, _notes, _noteDates, _journal);

  // Remplace toutes les données par une sauvegarde valide, sans rien modifier
  // si elle est invalide.
  Future<void> importData(String value) async {
    if (_busy) throw StateError('Une sauvegarde est déjà en cours.');
    _apply(value);
    await _save();
  }

  String _encode(
    Set<String> completed,
    Set<String> favorites,
    Map<String, String> notes,
    Map<String, DateTime> noteDates,
    List<JournalEntry> journal,
  ) => jsonEncode({
    'completed': completed.toList(),
    'favorites': favorites.toList(),
    'notes': notes,
    'noteDates': noteDates.map(
      (id, date) => MapEntry(id, date.toUtc().toIso8601String()),
    ),
    'journal': journal.map((entry) => entry.toJson()).toList(),
    if (_dailyKey != null) 'daily': {'date': _dailyKey, 'wins': _dailyWins},
    'dailyBonus': _dailyBonus,
  });

  void _apply(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic> ||
        decoded['completed'] is! List ||
        decoded['favorites'] is! List ||
        (decoded.containsKey('notes') &&
            (decoded['notes'] is! Map ||
                !(decoded['notes'] as Map).entries.every(
                  (entry) => entry.key is String && entry.value is String,
                ))) ||
        (decoded.containsKey('noteDates') &&
            (decoded['noteDates'] is! Map ||
                !(decoded['noteDates'] as Map).entries.every(
                  (entry) =>
                      entry.key is String &&
                      entry.value is String &&
                      DateTime.tryParse(entry.value as String) != null,
                ))) ||
        (decoded.containsKey('journal') && decoded['journal'] is! List) ||
        (decoded.containsKey('daily') &&
            (decoded['daily'] is! Map ||
                (decoded['daily'] as Map)['date'] is! String ||
                (decoded['daily'] as Map)['wins'] is! int)) ||
        (decoded.containsKey('dailyBonus') && decoded['dailyBonus'] is! int) ||
        !(decoded['completed'] as List).every((item) => item is String) ||
        !(decoded['favorites'] as List).every((item) => item is String)) {
      throw const FormatException('Données de progression invalides');
    }
    final notes = decoded.containsKey('notes')
        ? Map<String, String>.from(decoded['notes'] as Map)
        : <String, String>{};
    final noteDates = <String, DateTime>{};
    if (decoded.containsKey('noteDates')) {
      for (final entry in (decoded['noteDates'] as Map).entries) {
        noteDates[entry.key as String] = DateTime.parse(entry.value as String);
      }
    }
    final journal = decoded.containsKey('journal')
        ? (decoded['journal'] as List).map(JournalEntry.fromJson).toList()
        : <JournalEntry>[];
    if (journal.map((entry) => entry.id).toSet().length != journal.length ||
        noteDates.keys.any((id) => !notes.containsKey(id))) {
      throw const FormatException('Données de confidences invalides');
    }
    _completed = (decoded['completed'] as List).cast<String>().toSet();
    _favorites = (decoded['favorites'] as List).cast<String>().toSet();
    _notes = notes;
    _noteDates = noteDates;
    _journal = journal;
    if (decoded['daily'] is Map) {
      final daily = decoded['daily'] as Map;
      _dailyKey = daily['date'] as String;
      _dailyWins = daily['wins'] as int;
    }
    _dailyBonus = (decoded['dailyBonus'] as int?) ?? 0;
    if (!_disposed) notifyListeners();
  }

  Future<void> complete(String scenarioId) async {
    if (_completed.contains(scenarioId)) return;
    await _save(completed: {..._completed, scenarioId});
  }

  Future<void> toggleFavorite(String id) async {
    final favorites = {..._favorites};
    if (!favorites.remove(id)) favorites.add(id);
    await _save(favorites: favorites);
  }

  Future<void> saveNote(String scenarioId, String text) async {
    if (text.trim().isEmpty) {
      throw ArgumentError('La confidence ne peut pas être vide.');
    }
    await _save(
      notes: {..._notes, scenarioId: text},
      noteDates: {..._noteDates, scenarioId: DateTime.now().toUtc()},
    );
  }

  Future<void> deleteNote(String scenarioId) async {
    final notes = {..._notes}..remove(scenarioId);
    final noteDates = {..._noteDates}..remove(scenarioId);
    await _save(notes: notes, noteDates: noteDates);
  }

  Future<JournalEntry> createJournalEntry({
    required String moduleId,
    required String subject,
    required String text,
  }) async {
    if (moduleId.isEmpty || subject.trim().isEmpty || text.trim().isEmpty) {
      throw ArgumentError('Le thème, le sujet et le texte sont nécessaires.');
    }
    final now = DateTime.now().toUtc();
    var id = now.microsecondsSinceEpoch.toString();
    var suffix = 0;
    while (_journal.any((entry) => entry.id == id)) {
      id = '${now.microsecondsSinceEpoch}-${++suffix}';
    }
    final entry = JournalEntry(
      id: id,
      moduleId: moduleId,
      subject: subject.trim(),
      text: text,
      createdAt: now,
      updatedAt: now,
    );
    await _save(journal: [..._journal, entry]);
    return entry;
  }

  Future<void> updateJournalEntry({
    required String id,
    required String subject,
    required String text,
  }) async {
    if (subject.trim().isEmpty || text.trim().isEmpty) {
      throw ArgumentError('Le sujet et le texte sont nécessaires.');
    }
    final index = _journal.indexWhere((entry) => entry.id == id);
    if (index < 0) throw StateError('Confidence introuvable.');
    final old = _journal[index];
    final journal = [..._journal];
    journal[index] = JournalEntry(
      id: old.id,
      moduleId: old.moduleId,
      subject: subject.trim(),
      text: text,
      createdAt: old.createdAt,
      updatedAt: DateTime.now().toUtc(),
    );
    await _save(journal: journal);
  }

  Future<void> deleteJournalEntry(String id) async {
    if (!_journal.any((entry) => entry.id == id)) {
      throw StateError('Confidence introuvable.');
    }
    await _save(journal: _journal.where((entry) => entry.id != id).toList());
  }

  Future<void> eraseAll() async {
    if (_busy) throw StateError('Une sauvegarde est déjà en cours.');
    _busy = true;
    if (!_disposed) notifyListeners();
    try {
      await _store.write(
        jsonEncode({
          'completed': <String>[],
          'favorites': <String>[],
          'notes': <String, String>{},
          'noteDates': <String, String>{},
          'journal': <Object>[],
          'dailyBonus': 0,
        }),
      );
      _completed = {};
      _favorites = {};
      _notes = {};
      _noteDates = {};
      _journal = [];
      _dailyKey = null;
      _dailyWins = 0;
      _dailyBonus = 0;
      _shield = 100;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _save({
    Set<String>? completed,
    Set<String>? favorites,
    Map<String, String>? notes,
    Map<String, DateTime>? noteDates,
    List<JournalEntry>? journal,
  }) async {
    if (_busy) throw StateError('Une sauvegarde est déjà en cours.');
    final nextCompleted = completed ?? _completed;
    final nextFavorites = favorites ?? _favorites;
    final nextNotes = notes ?? _notes;
    final nextNoteDates = noteDates ?? _noteDates;
    final nextJournal = journal ?? _journal;
    _busy = true;
    if (!_disposed) notifyListeners();
    try {
      await _store.write(
        _encode(
          nextCompleted,
          nextFavorites,
          nextNotes,
          nextNoteDates,
          nextJournal,
        ),
      );
      _completed = nextCompleted;
      _favorites = nextFavorites;
      _notes = nextNotes;
      _noteDates = nextNoteDates;
      _journal = nextJournal;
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
