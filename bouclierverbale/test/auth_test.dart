import 'dart:async';

import 'package:bouclierverbale/auth.dart';
import 'package:bouclierverbale/main.dart';
import 'package:bouclierverbale/progress.dart';
import 'package:bouclierverbale/scenarios.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _SignedOutClient implements AuthClient {
  @override
  Future<AuthSession> fetch() async => const AuthSession.signedOut();
}

class _EmptyStore implements ProgressStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String value) async {}
}

void main() {
  testWidgets(
    'Sans connexion, les domaines sont bloqués mais le reste reste libre',
    (tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MyApp(store: _EmptyStore(), authClient: _SignedOutClient()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Connexion'), findsOneWidget);

      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      unawaited(navigator.pushNamed('/domaine-1'));
      await tester.pumpAndSettle();
      expect(find.text('Connectez-vous pour jouer'), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing);

      navigator.pop();
      await tester.pumpAndSettle();
      unawaited(navigator.pushNamed('/confidences'));
      await tester.pumpAndSettle();
      expect(find.text('Connectez-vous pour jouer'), findsNothing);
      expect(domains, isNotEmpty);
    },
  );
}
