import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/app.dart';
import 'package:portfoycep/core/router/app_router.dart';

void main() {
  testWidgets('uygulama Türkçe olarak açılış ekranıyla başlar', (tester) async {
    await tester.pumpWidget(PortfoyCepApp(initialize: () async {}));
    await tester.pumpAndSettle();

    final title = find.text('PortföyCep');
    expect(title, findsOneWidget);
    expect(
      Localizations.localeOf(tester.element(title)),
      const Locale('tr', 'TR'),
    );
  });

  testWidgets('bilinmeyen adres uyarı gösterir ve geri döndürür', (
    tester,
  ) async {
    final router = createRouter(initialLocation: '/yok');
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Bu sayfa bulunamadı.'), findsOneWidget);

    await tester.tap(find.text('Ana sayfaya dön'));
    await tester.pumpAndSettle();
    expect(find.text('PortföyCep'), findsOneWidget);
  });
}
