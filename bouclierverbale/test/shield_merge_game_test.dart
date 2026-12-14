import 'dart:async';
import 'dart:convert';

import 'package:bouclierverbale/progress.dart';
import 'package:bouclierverbale/shield_merge_content.dart';
import 'package:bouclierverbale/shield_merge_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class ShieldMemoryStore implements ProgressStore {
  String? value;
  bool failWrites = false;
  Completer<void>? pendingWrite;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async {
    if (failWrites) throw StateError('write failed');
    await pendingWrite?.future;
    this.value = value;
  }
}

void main() {
  test('Les formulations restent distinctes et illimitées', () {
    final phrases = [
      for (var level = 1; level <= 200; level++) shieldPhrase(level),
    ];
    expect(phrases.toSet(), hasLength(200));
    expect(shieldTitle(1), 'Travail · Parade de base');
    expect(shieldTitle(9), 'Travail · Riposte posée');
    expect(shieldPhrase(1000000), isNotEmpty);
  });

  Widget game(ShieldMemoryStore store) => MaterialApp(
    home: Scaffold(body: ShieldMergeGame(store: store)),
  );

  testWidgets('Fusionne deux boucliers et restaure le résultat', (
    tester,
  ) async {
    final store = ShieldMemoryStore();
    await tester.pumpWidget(game(store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ajouter une parade de base'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter une parade de base'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shield-1')));
    await tester.tap(find.byKey(const ValueKey('shield-0')));
    await tester.pumpAndSettle();

    expect(find.text('Niveau 1'), findsNothing);
    expect(find.text('Niveau 2'), findsOneWidget);
    expect(jsonDecode(store.value!), [2]);

    await tester.tap(find.text('Ajouter une parade de base'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shield-0')));
    await tester.tap(find.byKey(const ValueKey('shield-1')));
    await tester.pumpAndSettle();
    expect(
      find.text('Choisissez deux boucliers de même niveau.'),
      findsOneWidget,
    );
    expect(jsonDecode(store.value!), [2, 1]);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(game(store));
    await tester.pumpAndSettle();
    expect(find.text('Niveau 2'), findsOneWidget);
    expect(find.text('Niveau 1'), findsOneWidget);
  });

  testWidgets('Signale les erreurs sans remplacer les données sauvegardées', (
    tester,
  ) async {
    final store = ShieldMemoryStore()..value = 'invalide';
    await tester.pumpWidget(game(store));
    await tester.pumpAndSettle();
    expect(find.text('Impossible de charger les boucliers.'), findsOneWidget);
    expect(find.text('Ajouter une parade de base'), findsNothing);
    expect(store.value, 'invalide');

    store.value = '[1]';
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    store.failWrites = true;
    await tester.tap(find.text('Ajouter une parade de base'));
    await tester.pumpAndSettle();
    expect(
      find.text('Impossible de sauvegarder les boucliers. Réessayez.'),
      findsOneWidget,
    );
    expect(find.text('Niveau 1'), findsOneWidget);
    expect(store.value, '[1]');

    store.failWrites = false;
    await tester.tap(find.text('Ajouter une parade de base'));
    await tester.pumpAndSettle();
    expect(find.text('Niveau 1'), findsNWidgets(2));
    expect(jsonDecode(store.value!), [1, 1]);
  });

  testWidgets('Bloque les actions pendant une sauvegarde', (tester) async {
    final store = ShieldMemoryStore();
    await tester.pumpWidget(game(store));
    await tester.pumpAndSettle();
    store.pendingWrite = Completer<void>();
    await tester.tap(find.text('Ajouter une parade de base'));
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    store.pendingWrite!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Niveau 1'), findsOneWidget);
  });
}
