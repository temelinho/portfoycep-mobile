import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/app_tester.dart';
import '../../support/session_harness.dart';

void main() {
  testWidgets('NFR-07: seçilen tema uygulanır ve saklanır', (tester) async {
    final harness = SessionHarness();
    await pumpSignedIn(tester, harness);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ayarlar'));
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    expect(harness.themes.mode, ThemeMode.light);

    await tester.tap(find.text('Koyu'));
    await tester.pumpAndSettle();
    expect(harness.themes.mode, ThemeMode.dark);
    verify(() => harness.settings.saveThemeMode(ThemeMode.dark)).called(1);
  });
}
