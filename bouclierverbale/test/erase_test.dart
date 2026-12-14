import 'package:bouclierverbale/information_screen.dart';
import 'package:bouclierverbale/progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget_test.dart' show MemoryStore;

void main() {
  testWidgets('Tout effacer supprime la progression après confirmation', (
    tester,
  ) async {
    final store = MemoryStore();
    final progress = ProgressController(store);
    await progress.toggleFavorite('x');
    expect(progress.isFavorite('x'), isTrue);

    await tester.pumpWidget(
      MaterialApp(home: InformationScreen(onEraseAll: progress.eraseAll)),
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(OutlinedButton, 'Tout effacer'),
      300,
    );
    await tester.ensureVisible(
      find.widgetWithText(OutlinedButton, 'Tout effacer'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Tout effacer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(progress.isFavorite('x'), isTrue);

    await tester.ensureVisible(
      find.widgetWithText(OutlinedButton, 'Tout effacer'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Tout effacer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Tout effacer'));
    await tester.pumpAndSettle();
    expect(progress.isFavorite('x'), isFalse);
    expect(find.text('Toutes vos données ont été effacées.'), findsOneWidget);
  });
}
