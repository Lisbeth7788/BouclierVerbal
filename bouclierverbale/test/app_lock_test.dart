import 'package:bouclierverbale/app_lock.dart';
import 'package:bouclierverbale/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget_test.dart' show MemoryStore;

void main() {
  test('Le code est haché, vérifié et bloqué après trop d’essais', () async {
    var now = DateTime(2026, 1, 1);
    final store = InMemoryLockStore();
    final lock = AppLockController(store, clock: () => now);
    await lock.setPin('1234');
    expect(await store.read(), isNot(contains('1234')));

    lock.lock();
    expect(lock.locked, isTrue);
    for (var i = 0; i < AppLockController.maxFailures; i++) {
      expect(lock.unlock('0000'), isFalse);
    }
    expect(lock.unlock('1234'), isFalse);
    now = now.add(AppLockController.lockoutDuration);
    expect(lock.unlock('1234'), isTrue);
    expect(lock.locked, isFalse);

    final reloaded = AppLockController(store)..lock();
    await reloaded.load();
    expect(reloaded.locked, isTrue);
    await expectLater(reloaded.setPin('12'), throwsArgumentError);
  });

  testWidgets('L’application demande le code avant d’afficher l’accueil', (
    tester,
  ) async {
    final lockStore = InMemoryLockStore();
    await AppLockController(lockStore).setPin('4321');

    await tester.pumpWidget(MyApp(store: MemoryStore(), lockStore: lockStore));
    await tester.pumpAndSettle();
    expect(find.text('Entrez votre code.'), findsOneWidget);
    expect(find.text('Votre espace'), findsNothing);

    await tester.enterText(find.byType(TextField), '0000');
    await tester.tap(find.text('Déverrouiller'));
    await tester.pumpAndSettle();
    expect(find.text('Code incorrect.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '4321');
    await tester.tap(find.text('Déverrouiller'));
    await tester.pumpAndSettle();
    expect(find.text('Entrez votre code.'), findsNothing);
    expect(find.text('Votre espace'), findsOneWidget);
  });
}
