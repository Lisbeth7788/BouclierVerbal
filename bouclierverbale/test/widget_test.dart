import 'dart:async';
import 'dart:convert';

import 'package:bouclierverbale/main.dart';
import 'package:bouclierverbale/game_widgets.dart';
import 'package:bouclierverbale/progress.dart';
import 'package:bouclierverbale/scenarios.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore implements ProgressStore {
  String? value;
  bool failReads = false;
  bool failWrites = false;
  int writes = 0;

  @override
  Future<String?> read() async {
    if (failReads) throw StateError('read failed');
    return value;
  }

  @override
  Future<void> write(String value) async {
    if (failWrites) throw StateError('write failed');
    writes++;
    this.value = value;
  }
}

void main() {
  test('Les scénarios et les favoris ont des identifiants uniques', () {
    final scenarios = modules.expand((module) => module.scenarios).toList();
    final phrases = modules.expand((module) => module.phrases).toList();
    expect(domains, hasLength(10));
    expect(
      scenarios.map((scenario) => scenario.id).toSet(),
      hasLength(scenarios.length),
    );
    expect(
      scenarios.map((scenario) => scenario.situation).toSet(),
      hasLength(scenarios.length),
    );
    expect(
      phrases.map((phrase) => phrase.id).toSet(),
      hasLength(phrases.length),
    );
    for (final scenario in scenarios) {
      expect(scenario.options, hasLength(3));
      expect(
        scenario.options.map((option) => option.text).toSet(),
        hasLength(3),
      );
      expect(scenario.explanation.trim(), isNotEmpty);
      expect(
        scenario.options.where((option) => option.isTempered),
        hasLength(1),
      );
    }
    for (final domain in domains) {
      expect(domain.modules, isNotEmpty);
      for (final module in domain.modules) {
        expect(module.scenarios, hasLength(10));
        expect(module.phrases, isNotEmpty);
      }
    }
    expect(
      scenarios.map((scenario) => scenario.id),
      containsAll([
        'travail-generalisation',
        'travail-lenteur',
        'travail-erreur',
        'proches-egoisme',
        'proches-apparence',
        'proches-choix',
        'proches-disponibilite',
        'social-idee',
        'social-insulte',
        'social-blague',
        'social-exclusion',
      ]),
    );
    expect(
      phrases.map((phrase) => phrase.id),
      containsAll([
        'travail-precisions',
        'travail-priorites',
        'proches-fait',
        'proches-limite',
        'proches-pause',
        'social-desaccord',
        'social-ton',
        'social-recul',
      ]),
    );
  });

  test(
    'Le score ne compte chaque scénario qu’une fois et reste enregistré',
    () async {
      final store = MemoryStore();
      final progress = ProgressController(store);
      final scenario = modules.first.scenarios.first;
      await progress.load();
      await progress.complete(scenario.id);
      await progress.complete(scenario.id);
      await progress.toggleFavorite(scenarioFavoriteId(scenario));
      expect(progress.score, 1);
      expect(store.writes, 2);

      final restored = ProgressController(store);
      await restored.load();
      expect(restored.score, 1);
      expect(restored.isFavorite(scenarioFavoriteId(scenario)), isTrue);
      await restored.toggleFavorite(scenarioFavoriteId(scenario));
      final reloaded = ProgressController(store);
      await reloaded.load();
      expect(reloaded.isFavorite(scenarioFavoriteId(scenario)), isFalse);
      progress.dispose();
      restored.dispose();
      reloaded.dispose();
    },
  );

  test('Une sauvegarde échouée ne modifie pas la progression', () async {
    final store = MemoryStore()..failWrites = true;
    final progress = ProgressController(store);
    await expectLater(
      progress.complete(modules.first.scenarios.first.id),
      throwsStateError,
    );
    await expectLater(progress.toggleFavorite('phrase:test'), throwsStateError);
    expect(progress.score, 0);
    expect(progress.isFavorite('phrase:test'), isFalse);
    expect(progress.busy, isFalse);
    progress.dispose();
  });

  test(
    'Les confidences persistent et préservent les anciennes données',
    () async {
      final scenario = modules.first.scenarios.first;
      final noteId = 'scenario:${scenario.id}';
      final store = MemoryStore()
        ..value = jsonEncode({
          'completed': [scenario.id],
          'favorites': [scenarioFavoriteId(scenario)],
        });
      final progress = ProgressController(store);
      await progress.load();
      await progress.saveNote(noteId, 'Première confidence');
      await progress.saveNote(noteId, 'Confidence modifiée');
      await progress.saveNote('theme:${modules.first.id}', 'Bilan');
      final restored = ProgressController(store);
      await restored.load();
      expect(restored.noteFor(noteId), 'Confidence modifiée');
      expect(restored.score, 1);
      expect(restored.isFavorite(scenarioFavoriteId(scenario)), isTrue);
      store.failWrites = true;
      await expectLater(restored.deleteNote(noteId), throwsStateError);
      expect(restored.noteFor(noteId), 'Confidence modifiée');
      await expectLater(restored.saveNote(noteId, '   '), throwsArgumentError);
      store.failWrites = false;
      await restored.deleteNote(noteId);
      final reloaded = ProgressController(store);
      await reloaded.load();
      expect(reloaded.noteFor(noteId), isNull);
      expect(reloaded.noteFor('theme:${modules.first.id}'), 'Bilan');
      expect(reloaded.score, 1);
      progress.dispose();
      restored.dispose();
      reloaded.dispose();
    },
  );

  test('Plusieurs confidences datées restent indépendantes', () async {
    final module = modules.first;
    final scenario = module.scenarios.first;
    final store = MemoryStore()
      ..value = jsonEncode({
        'completed': [scenario.id],
        'favorites': [scenarioFavoriteId(scenario)],
        'notes': {'scenario:${scenario.id}': 'Ancienne confidence'},
      });
    final progress = ProgressController(store);
    await progress.load();
    expect(progress.noteDateFor('scenario:${scenario.id}'), isNull);
    final first = await progress.createJournalEntry(
      moduleId: module.id,
      subject: 'Premier sujet',
      text: 'Premier texte',
    );
    final second = await progress.createJournalEntry(
      moduleId: module.id,
      subject: 'Autre sujet',
      text: 'Autre texte',
    );
    expect(first.id, isNot(second.id));
    await progress.updateJournalEntry(
      id: first.id,
      subject: 'Sujet modifié',
      text: 'Texte modifié',
    );
    await progress.saveNote('scenario:${scenario.id}', 'Ancienne modifiée');
    final restored = ProgressController(store);
    await restored.load();
    final entries = restored.journalFor(module.id);
    expect(entries, hasLength(2));
    expect(entries.first.subject, 'Sujet modifié');
    expect(entries.first.createdAt, first.createdAt);
    expect(entries.first.updatedAt.isBefore(first.createdAt), isFalse);
    expect(entries.last.text, 'Autre texte');
    expect(restored.noteDateFor('scenario:${scenario.id}'), isNotNull);
    expect(restored.score, 1);
    expect(restored.isFavorite(scenarioFavoriteId(scenario)), isTrue);
    store.failWrites = true;
    await expectLater(restored.deleteJournalEntry(first.id), throwsStateError);
    expect(restored.journalFor(module.id), hasLength(2));
    store.failWrites = false;
    await restored.deleteJournalEntry(first.id);
    final reloaded = ProgressController(store);
    await reloaded.load();
    expect(reloaded.journalFor(module.id).single.id, second.id);
    expect(reloaded.noteFor('scenario:${scenario.id}'), 'Ancienne modifiée');
    progress.dispose();
    restored.dispose();
    reloaded.dispose();
  });

  test(
    'Des confidences mal datées ne sont pas chargées silencieusement',
    () async {
      final store = MemoryStore()
        ..value = jsonEncode({
          'completed': <String>[],
          'favorites': <String>[],
          'journal': [
            {
              'id': '1',
              'moduleId': modules.first.id,
              'subject': 'Sujet',
              'text': 'Texte',
              'createdAt': 'date invalide',
              'updatedAt': '2026-01-01T10:00:00Z',
            },
          ],
        });
      final progress = ProgressController(store);
      await expectLater(progress.load(), throwsFormatException);
      expect(store.writes, 0);
      progress.dispose();
    },
  );

  testWidgets(
    'Confidence facultative : écrire, retrouver, modifier et supprimer',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = MemoryStore();
      await tester.pumpWidget(MyApp(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Professionnel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Critiques et retours'));
      await tester.pumpAndSettle();
      expect(find.text('Écrire une confidence (facultatif)'), findsNothing);
      final scenario = modules.first.scenarios.first;
      await tester.tap(find.text(scenario.options.first.text));
      await tester.pump();
      await tester.tap(find.text('Valider ma réponse'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.text('Écrire une confidence (facultatif)'),
      );
      await tester.tap(find.text('Écrire une confidence (facultatif)'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Mon ressenti');
      await tester.pump();
      await tester.tap(find.text('Enregistrer sur cet appareil'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pumpWidget(MyApp(key: UniqueKey(), store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mes confidences'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(domains.first.title));
      await tester.pumpAndSettle();
      await tester.tap(find.text(scenario.situation));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Mon ressenti',
      );
      await tester.enterText(find.byType(TextField), 'Ressenti modifié');
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Quitter sans enregistrer ?'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer sur cet appareil'));
      await tester.pumpAndSettle();
      store.failWrites = true;
      await tester.tap(find.text('Supprimer cette confidence'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Impossible de supprimer la confidence. Réessayez.'),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Ressenti modifié',
      );
      store.failWrites = false;
      await tester.tap(find.text('Supprimer cette confidence'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer').last);
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(scenario.situation), findsNothing);
    },
  );

  testWidgets('Un bilan distinct est proposé au dernier scénario', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MyApp(store: MemoryStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Professionnel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Critiques et retours'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scénario 10').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(modules.first.scenarios.last.options.first.text),
    );
    await tester.pump();
    await tester.tap(find.text('Valider ma réponse'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.text('Écrire un bilan du thème (facultatif)'),
    );
    await tester.tap(find.text('Écrire un bilan du thème (facultatif)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mon bilan');
    await tester.pump();
    await tester.tap(find.text('Enregistrer sur cet appareil'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes confidences'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(domains.first.title));
    await tester.pumpAndSettle();
    expect(
      find.text('Bilan du thème : ${modules.first.title}'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Les favoris sont regroupés et les groupes vides restent visibles',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final firstDomain = domains.first;
      final secondDomain = domains[1];
      final firstModule = firstDomain.modules.first;
      final otherModule = secondDomain.modules[1];
      final secondModule = secondDomain.modules.first;
      final scenario = firstModule.scenarios.first;
      final phrase = secondModule.phrases.first;
      final store = MemoryStore()
        ..value = jsonEncode({
          'completed': <String>[],
          'favorites': [
            scenarioFavoriteId(scenario),
            phraseFavoriteId(otherModule.phrases.first),
            phraseFavoriteId(phrase),
          ],
        });

      await tester.pumpWidget(MyApp(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mes favoris'));
      await tester.pumpAndSettle();
      expect(find.text(firstDomain.title), findsOneWidget);
      expect(find.text(firstModule.title), findsNothing);
      await tester.tap(find.text(firstDomain.title));
      await tester.tap(find.text(secondDomain.title));
      await tester.pumpAndSettle();
      expect(find.text('1 favori'), findsWidgets);
      expect(find.text('2 favoris'), findsWidgets);
      expect(find.text(firstModule.title), findsOneWidget);
      expect(find.text(otherModule.title), findsOneWidget);
      expect(find.text(secondDomain.title), findsOneWidget);
      final scenarioTitle = find.text('Scénario · ${firstModule.title}');
      expect(scenarioTitle, findsOneWidget);
      expect(find.text(scenario.situation), findsNothing);
      await tester.tap(scenarioTitle);
      await tester.pumpAndSettle();
      expect(find.text('Critique'), findsOneWidget);
      expect(find.text('Retour'), findsOneWidget);
      expect(find.text(scenario.situation), findsOneWidget);
      expect(find.text(scenario.temperedOption.text), findsOneWidget);
      await tester.tap(find.text(firstModule.title));
      await tester.pumpAndSettle();
      expect(scenarioTitle, findsNothing);
      await tester.tap(find.text(firstModule.title));
      await tester.pumpAndSettle();
      expect(scenarioTitle, findsOneWidget);
      expect(find.text(secondModule.title), findsOneWidget);
      final phraseTitle = find.text('Phrase · ${secondModule.title}');
      await tester.tap(phraseTitle);
      await tester.pumpAndSettle();
      final tile = find
          .ancestor(of: find.text(phrase.text), matching: find.byType(GameCard))
          .first;
      await tester.tap(
        find.descendant(
          of: tile,
          matching: find.byTooltip('Retirer des favoris'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(secondDomain.title), findsOneWidget);
      expect(find.text(secondModule.title), findsOneWidget);
      expect(find.text(phrase.text), findsNothing);
      expect(find.textContaining('Aucun favori dans ce thème'), findsOneWidget);
    },
  );

  testWidgets('Les domaines et thèmes restent accessibles sans favori', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MyApp(store: MemoryStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes favoris'));
    await tester.pumpAndSettle();
    expect(find.text(domains.first.title), findsOneWidget);
    await tester.tap(find.text(domains.first.title));
    await tester.pumpAndSettle();
    expect(find.text(modules.first.title), findsOneWidget);
    await tester.tap(find.text(modules.first.title));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucun favori dans ce thème'), findsOneWidget);
  });

  testWidgets('Favoris dépliables sur petit écran avec texte agrandi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final scenario = modules.first.scenarios.first;
    final store = MemoryStore()
      ..value = jsonEncode({
        'completed': <String>[],
        'favorites': [scenarioFavoriteId(scenario)],
      });

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Mes favoris'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes favoris'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(domains.first.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scénario · ${modules.first.title}'));
    await tester.pumpAndSettle();
    expect(find.text(scenario.temperedOption.text), findsOneWidget);
  });

  testWidgets('Les confidences sont regroupées sans exposer leur texte', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final firstDomain = domains.first;
    final secondDomain = domains[1];
    final firstModule = firstDomain.modules.first;
    final secondModule = secondDomain.modules.first;
    final firstScenario = firstModule.scenarios.first;
    final secondScenario = secondModule.scenarios.first;
    final store = MemoryStore()
      ..value = jsonEncode({
        'completed': <String>[],
        'favorites': <String>[],
        'notes': {
          'scenario:${firstScenario.id}': 'Texte privé à ne pas afficher',
          'theme:${firstModule.id}': 'Bilan privé',
          'scenario:${secondScenario.id}': 'Autre texte privé',
        },
      });

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes confidences'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(firstDomain.title));
    await tester.tap(find.text(secondDomain.title));
    await tester.pumpAndSettle();
    expect(find.text(firstDomain.title), findsOneWidget);
    expect(find.text(firstModule.title), findsOneWidget);
    expect(find.text(secondDomain.title), findsOneWidget);
    expect(find.text(secondModule.title), findsOneWidget);
    expect(find.text('Bilan du thème : ${firstModule.title}'), findsOneWidget);
    expect(find.textContaining('Date inconnue'), findsNWidgets(3));
    expect(find.text('Texte privé à ne pas afficher'), findsNothing);
    expect(find.text('Bilan privé'), findsNothing);
    await tester.tap(find.text(secondScenario.situation));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Autre texte privé',
    );
    await tester.tap(find.text('Supprimer cette confidence'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer').last);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(secondDomain.title), findsOneWidget);
    expect(find.text(secondScenario.situation), findsNothing);
    expect(find.text(firstScenario.situation), findsOneWidget);
    await tester.tap(find.byTooltip('Supprimer la confidence').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Bilan du thème : ${firstModule.title}'), findsOneWidget);
    await tester.tap(find.byTooltip('Supprimer la confidence').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Bilan du thème : ${firstModule.title}'), findsNothing);
    expect(find.text(firstScenario.situation), findsOneWidget);
  });

  testWidgets('Créer, dater, modifier et supprimer plusieurs confidences', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemoryStore();
    final domain = domains[1];
    final module = domain.modules.first;
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes confidences'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(domain.title));
    await tester.pumpAndSettle();
    expect(find.text(domain.modules[1].title), findsOneWidget);
    await tester.tap(find.text(module.title));
    await tester.pumpAndSettle();
    for (final subject in ['Premier sujet', 'Deuxième sujet']) {
      await tester.tap(find.text('Nouvelle confidence'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, subject);
      await tester.enterText(find.byType(TextField).last, 'Texte $subject');
      await tester.pump();
      await tester.tap(find.text('Enregistrer sur cet appareil'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    expect(find.text('Premier sujet'), findsOneWidget);
    expect(find.text('Deuxième sujet'), findsOneWidget);
    expect(find.textContaining('Créée le '), findsNWidgets(2));
    expect(find.text('Texte Premier sujet'), findsNothing);
    await tester.tap(find.text('Premier sujet'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Sujet modifié');
    await tester.enterText(find.byType(TextField).last, 'Texte modifié');
    await tester.pump();
    await tester.tap(find.text('Enregistrer sur cet appareil'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sujet modifié'), findsOneWidget);
    expect(find.textContaining('Modifiée le '), findsOneWidget);
    await tester.tap(find.text('Deuxième sujet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer cette confidence'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer').last);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Deuxième sujet'), findsNothing);
    await tester.pumpWidget(MyApp(key: UniqueKey(), store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes confidences'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(domain.title));
    await tester.pumpAndSettle();
    expect(find.text('Sujet modifié'), findsOneWidget);
    expect(find.text('Deuxième sujet'), findsNothing);
  });

  testWidgets(
    'Validation, score et favoris survivent à une nouvelle ouverture',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = MemoryStore();
      await tester.pumpWidget(MyApp(store: store));
      await tester.pumpAndSettle();
      expect(find.text('Score : 0 / 190'), findsOneWidget);
      await tester.tap(find.text('Professionnel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Critiques et retours'));
      await tester.pumpAndSettle();

      final firstScenario = modules.first.scenarios.first;
      expect(find.text('Scénario 1 sur 10'), findsOneWidget);
      final validate = find.widgetWithText(FilledButton, 'Valider ma réponse');
      expect(tester.widget<FilledButton>(validate).onPressed, isNull);
      await tester.tap(find.text(firstScenario.options.first.text));
      await tester.pump();
      await tester.tap(validate);
      await tester.pumpAndSettle();
      expect(find.text('Une réponse plus tempérée'), findsOneWidget);
      expect(find.text('Scénarios réussis : 0 / 10'), findsOneWidget);

      final answerCard = find.ancestor(
        of: find.text(firstScenario.explanation),
        matching: find.byType(Card),
      );
      await tester.tap(
        find.descendant(
          of: answerCard,
          matching: find.byTooltip('Ajouter aux favoris'),
        ),
      );
      await tester.pumpAndSettle();
      final phrase = modules.first.phrases.first;
      final phraseTile = find
          .ancestor(of: find.text(phrase.text), matching: find.byType(GameCard))
          .first;
      await tester.tap(
        find.descendant(
          of: phraseTile,
          matching: find.byTooltip('Ajouter aux favoris'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scénario suivant'));
      await tester.pumpAndSettle();
      final secondScenario = modules.first.scenarios[1];
      await tester.tap(find.text(secondScenario.temperedOption.text));
      await tester.pump();
      await tester.tap(validate);
      await tester.pumpAndSettle();
      expect(find.text('Réponse tempérée'), findsOneWidget);
      expect(find.text('Scénarios réussis : 1 / 10'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Score : 1 / 190'), findsOneWidget);

      await tester.pumpWidget(MyApp(key: UniqueKey(), store: store));
      await tester.pumpAndSettle();
      expect(find.text('Score : 1 / 190'), findsOneWidget);
      await tester.tap(find.text('Mes favoris'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(domains.first.title));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scénario · ${modules.first.title}'));
      await tester.pumpAndSettle();
      expect(find.text(firstScenario.temperedOption.text), findsOneWidget);
      await tester.tap(find.text('Phrase · ${modules.first.title}'));
      await tester.pumpAndSettle();
      expect(find.text(phrase.text), findsOneWidget);
      final favoriteTile = find
          .ancestor(of: find.text(phrase.text), matching: find.byType(GameCard))
          .first;
      await tester.tap(
        find.descendant(
          of: favoriteTile,
          matching: find.byTooltip('Retirer des favoris'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(phrase.text), findsNothing);
    },
  );

  testWidgets('Les thèmes d’un domaine se choisissent sur la même page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final domain = domains[1];
    await tester.pumpWidget(MyApp(store: MemoryStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(domain.title));
    await tester.pumpAndSettle();
    expect(
      find.text(domain.modules.first.scenarios.first.situation),
      findsOneWidget,
    );
    await tester.tap(find.text(domain.modules[1].title));
    await tester.pumpAndSettle();
    expect(
      find.text(domain.modules[1].scenarios.first.situation),
      findsOneWidget,
    );
    expect(
      find.text(domain.modules.first.scenarios.first.situation),
      findsNothing,
    );
  });

  testWidgets('Un domaine a sa propre adresse', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MyApp(store: MemoryStore()));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(navigator.pushNamed('/domaine-1'));
    await tester.pumpAndSettle();
    expect(find.text(domains[1].title), findsWidgets);
    expect(find.byType(ChoiceChip), findsWidgets);
  });

  test(
    'La sauvegarde exportée se restaure et refuse les données invalides',
    () async {
      final source = ProgressController(MemoryStore());
      await source.toggleFavorite('a');
      await source.saveNote('scenario:x', 'secret');
      final target = ProgressController(MemoryStore());
      await target.importData(source.exportData());
      expect(target.isFavorite('a'), isTrue);
      expect(target.noteFor('scenario:x'), 'secret');
      await expectLater(target.importData('pas du json'), throwsException);
      expect(target.isFavorite('a'), isTrue);
    },
  );

  testWidgets('Le texte agrandi ne casse pas le duel', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          textScaler: TextScaler.linear(2),
        ),
        child: MyApp(store: MemoryStore()),
      ),
    );
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(navigator.pushNamed('/domaine-1'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Une erreur de chargement peut être réessayée', (tester) async {
    final store = MemoryStore()..failReads = true;
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    expect(
      find.text('Impossible de charger votre progression.'),
      findsOneWidget,
    );
    store.failReads = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Score : 0 / 190'), findsOneWidget);
  });

  testWidgets('Recherche sans accents et ouverture du scénario correspondant', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MyApp(store: MemoryStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Rechercher un scénario'));
    await tester.pumpAndSettle();
    final search = find.byType(TextField);
    await tester.enterText(search, '   ');
    await tester.pumpAndSettle();
    expect(find.text('Saisissez un mot-clé pour commencer.'), findsOneWidget);
    await tester.enterText(search, 'professionnel lent');
    await tester.pumpAndSettle();
    final scenario = domains.first.modules.first.scenarios[1];
    expect(find.text(scenario.situation), findsOneWidget);
    await tester.tap(find.text(scenario.situation));
    await tester.pumpAndSettle();
    expect(find.text('Scénario 2 sur 10'), findsOneWidget);
    expect(find.text(scenario.situation), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(search, 'motintrouvablexyz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun scénario trouvé.'), findsOneWidget);
  });

  testWidgets('La rubrique aide présente les ressources et limites légales', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(store: MemoryStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Aide et informations'));
    await tester.pumpAndSettle();
    expect(find.text('Votre sécurité d’abord'), findsOneWidget);
    expect(find.textContaining('le 112'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Mentions légales'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Mentions légales'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Hostinger'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Hostinger'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
  });

  testWidgets('Accès direct au scénario 6 sans compléter les précédents', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MyApp(store: MemoryStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Professionnel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Critiques et retours'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scénario 6').last);
    await tester.pumpAndSettle();
    expect(find.text('Scénario 6 sur 10'), findsOneWidget);
    expect(find.text(modules.first.scenarios[5].situation), findsOneWidget);
    expect(find.text('Scénarios réussis : 0 / 10'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byWidgetPredicate(
              (w) =>
                  w is LinearProgressIndicator &&
                  w.semanticsLabel == 'Scénarios réussis',
            ),
          )
          .value,
      0,
    );

    await tester.tap(find.text(modules.first.scenarios[5].temperedOption.text));
    await tester.pump();
    await tester.tap(find.text('Valider ma réponse'));
    await tester.pumpAndSettle();
    expect(find.text('Scénarios réussis : 1 / 10'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byWidgetPredicate(
              (w) =>
                  w is LinearProgressIndicator &&
                  w.semanticsLabel == 'Scénarios réussis',
            ),
          )
          .value,
      0.1,
    );
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scénario 1').last);
    await tester.pumpAndSettle();
    expect(find.text('Scénario 1 sur 10'), findsOneWidget);
    expect(find.text('Scénarios réussis : 1 / 10'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Valider ma réponse'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('Les anciennes données restent accessibles après classement', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemoryStore()
      ..value = jsonEncode({
        'completed': ['social-insulte', 'proches-apparence'],
        'favorites': ['scenario:social-insulte', 'phrase:proches-limite'],
      });

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Score : 2 / 190'), findsOneWidget);
    await tester.tap(find.text('Mes favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Numérique'), findsOneWidget);
    await tester.tap(find.text('Numérique'));
    await tester.tap(find.text('Famille'));
    await tester.pumpAndSettle();
    expect(find.text('Commentaires agressifs'), findsOneWidget);
    await tester.tap(find.text('Scénario · Commentaires agressifs'));
    await tester.pumpAndSettle();
    expect(find.text('Critique'), findsOneWidget);
    expect(find.text('Retour'), findsOneWidget);
    expect(find.text('Famille'), findsOneWidget);
    expect(find.text('Commentaires personnels'), findsOneWidget);
    expect(find.text('Phrase · Commentaires personnels'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Discriminations'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Discriminations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discriminations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remarques racistes'));
    await tester.pumpAndSettle();
    expect(find.text('Scénario 1 sur 10'), findsOneWidget);
  });

  testWidgets('Une erreur de score permet de réessayer la validation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemoryStore()..failWrites = true;
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Professionnel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Critiques et retours'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(modules.first.scenarios.first.temperedOption.text),
    );
    await tester.pump();
    final validate = find.text('Valider ma réponse');
    await tester.tap(validate);
    await tester.pumpAndSettle();
    expect(
      find.text('Impossible d’enregistrer le score. Réessayez.'),
      findsOneWidget,
    );
    expect(find.text('Scénarios réussis : 0 / 10'), findsOneWidget);
    expect(validate, findsOneWidget);

    store.failWrites = false;
    await tester.tap(validate);
    await tester.pumpAndSettle();
    expect(find.text('Réponse tempérée'), findsOneWidget);
    expect(find.text('Scénarios réussis : 1 / 10'), findsOneWidget);
  });

  testWidgets('Navigation utilisable sur un petit écran avec texte agrandi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(MyApp(store: MemoryStore()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Professionnel'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Professionnel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Professionnel'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Critiques et retours'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Critiques et retours'));
    await tester.pumpAndSettle();
    final answer = find.text(modules.first.scenarios.first.temperedOption.text);
    await tester.scrollUntilVisible(
      answer,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(answer);
    await tester.pumpAndSettle();
    await tester.tap(answer);
    await tester.pump();
    final validate = find.text('Valider ma réponse');
    await tester.scrollUntilVisible(
      validate,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(validate);
    await tester.pumpAndSettle();
    await tester.tap(validate);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Scénario suivant'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Scénario suivant'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('L’accueil suit un ordre clair sur grand et petit écran', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in [const Size(1200, 1800), const Size(390, 1800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = size.width < 560
          ? 1.3
          : 1;
      await tester.pumpWidget(MyApp(key: UniqueKey(), store: MemoryStore()));
      await tester.pumpAndSettle();

      final title = find.text('Bouclier Verbal');
      final hero = find.text('Votre voix mérite sa place.');
      final space = find.text('Votre espace');
      final progress = find.text('Votre progression');
      final favorites = find.text('Mes favoris');
      final notes = find.text('Mes confidences');
      final domainsHeading = find.text('Choisir un domaine');
      expect(tester.widget<Text>(hero).textAlign, TextAlign.center);
      expect(tester.widget<Text>(space).textAlign, TextAlign.center);
      expect(tester.widget<Text>(domainsHeading).textAlign, TextAlign.center);
      expect(find.textContaining('Un point par scénario'), findsNothing);
      expect(
        tester.getBottomLeft(title).dy,
        lessThan(tester.getTopLeft(hero).dy),
      );
      expect(
        tester.getBottomLeft(hero).dy,
        lessThan(tester.getTopLeft(space).dy),
      );
      expect(
        tester.getBottomLeft(space).dy,
        lessThan(tester.getTopLeft(progress).dy),
      );
      expect(
        tester.getBottomLeft(space).dy,
        lessThan(tester.getTopLeft(favorites).dy),
      );
      expect(
        tester.getBottomLeft(notes).dy,
        lessThan(tester.getTopLeft(domainsHeading).dy),
      );
      expect(
        tester.getBottomLeft(progress).dy,
        lessThan(tester.getTopLeft(favorites).dy),
      );
      if (size.width < 560) {
        expect(
          tester.getBottomLeft(favorites).dy,
          lessThan(tester.getTopLeft(notes).dy),
        );
      } else {
        expect(
          tester.getTopLeft(notes).dx,
          greaterThan(tester.getTopLeft(favorites).dx),
        );
        expect(
          tester.getTopLeft(notes).dy,
          closeTo(tester.getTopLeft(favorites).dy, 1),
        );
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Accueil et thèmes répartis sur un écran large et peu haut', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(620, 310);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MyApp(store: MemoryStore()));
    await tester.pumpAndSettle();
    final firstDomain = find.text('Professionnel');
    await tester.scrollUntilVisible(
      firstDomain,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(firstDomain);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Personnel')).dx,
      greaterThan(tester.getTopLeft(firstDomain).dx),
    );
    await tester.tap(firstDomain);
    await tester.pumpAndSettle();
    final firstTheme = find.text('Critiques et retours');
    expect(tester.getCenter(firstTheme).dy, lessThan(310));
    await tester.tap(firstTheme);
    await tester.pumpAndSettle();
    final scenario = find.text('Scénario 1 sur 10');
    final phrases = find.text('Phrases prêtes à l’emploi');
    final scenarioTop = tester.getTopLeft(scenario).dy;
    await tester.scrollUntilVisible(
      phrases,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(phrases, findsOneWidget);
    expect(scenarioTop, lessThan(310));
    expect(tester.takeException(), isNull);
  });
}
