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
    await tester.pumpWidget(
      PortfoyCepApp(themes: harness.themes, initialize: () => started.future),
    );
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
        images: harness.images,
        mail: harness.mail,
        users: harness.users,
        roles: harness.roles,
        locations: harness.locations,
        offices: harness.offices,
        invitations: harness.invitations,
        agents: harness.agents,
        cache: harness.cache,
      ),
    );
    await tester.pumpAndSettle();
    expect(title, findsOneWidget);

    harness.accounts.add(null);
    await tester.pumpAndSettle();
    final login = find.widgetWithText(FilledButton, 'Giriş yap');
    expect(login, findsOneWidget);

    await harness.themes.select(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(login)).brightness, Brightness.dark);
  });
}
