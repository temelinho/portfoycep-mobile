import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/app.dart';

import 'support/session_harness.dart';

void main() {
  testWidgets('uygulama Türkçe açılır, oturum yoksa girişe geçer', (
    tester,
  ) async {
    final harness = SessionHarness();
    final started = Completer<AppDependencies>();
    await tester.pumpWidget(PortfoyCepApp(initialize: () => started.future));
    await tester.pump();

    final title = find.text('PortföyCep');
    expect(title, findsOneWidget);
    expect(
      Localizations.localeOf(tester.element(title)),
      const Locale('tr', 'TR'),
    );

    started.complete(
      AppDependencies(
        auth: harness.auth,
        connectivity: harness.connectivity,
        users: harness.users,
        cache: harness.cache,
      ),
    );
    await tester.pumpAndSettle();
    expect(title, findsOneWidget);

    harness.accounts.add(null);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Giriş yap'), findsOneWidget);
  });
}
