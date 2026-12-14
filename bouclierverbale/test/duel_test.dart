import 'package:bouclierverbale/league.dart';
import 'package:bouclierverbale/main.dart';
import 'package:bouclierverbale/progress.dart';
import 'package:bouclierverbale/scenarios.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget_test.dart' show MemoryStore;

Future<void> openFirstModule(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MyApp(store: MemoryStore(), duelSeconds: 3));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Professionnel'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Critiques et retours'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  test(
    'Le défi du jour rapporte un bonus une seule fois et se réinitialise',
    () {
      var now = DateTime(2025, 3, 10, 9);
      final store = MemoryStore();
      final progress = ProgressController(store, clock: () => now);
      final target = progress.dailyChallenge.target;
      for (var i = 0; i < target + 2; i++) {
        progress.applyDuelResult(true);
      }
      expect(progress.dailyDone, isTrue);
      expect(progress.points, dailyBonusPoints);
      now = DateTime(2025, 3, 11, 9);
      expect(progress.dailyWins, 0);
      expect(progress.dailyDone, isFalse);
      expect(progress.points, dailyBonusPoints);
    },
  );

  test('Les ligues suivent les points', () {
    expect(leagueFor(0).name, 'Bronze');
    expect(leagueFor(250).name, 'Or');
    expect(nextLeague(250)!.name, 'Platine');
    expect(nextLeague(5000), isNull);
  });

  testWidgets('Le temps écoulé fait baisser le bouclier', (tester) async {
    await openFirstModule(tester);
    expect(find.text('Bouclier : 100 %'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Temps écoulé !'), findsOneWidget);
    expect(find.text('Bouclier : 75 %'), findsOneWidget);
  });

  testWidgets('Une mauvaise réponse baisse le bouclier et fige le temps', (
    tester,
  ) async {
    await openFirstModule(tester);
    final scenario = modules.first.scenarios.first;
    final wrong = scenario.options.firstWhere((o) => !o.isTempered);
    await tester.tap(find.text(wrong.text));
    await tester.pump();
    await tester.tap(find.text('Valider ma réponse'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Parade ratée'), findsOneWidget);
    expect(find.text('Bouclier : 75 %'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Bouclier : 75 %'), findsOneWidget);
  });
}
