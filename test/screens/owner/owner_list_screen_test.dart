import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/owner.dart';
import 'package:portfoycep/models/portfolio_scope.dart';
import 'package:portfoycep/models/user_role.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

/// TS-56: SCR-18.
void main() {
  late SessionHarness harness;
  setUp(() => harness = SessionHarness());

  Future<void> open(
    WidgetTester tester, {
    UserRole role = UserRole.agent,
    List<Owner> owners = const [],
  }) async {
    when(() => harness.owners.list(any(), after: any(named: 'after')))
        .thenAnswer((_) async => ResultPage(owners));
    final router = await pumpSignedIn(
      tester,
      harness,
      role: role,
      officeId: 'o1',
    );
    router.go(AppRoutes.owners);
    await tester.pumpAndSettle();
  }

  PortfolioScope scope() =>
      verify(
            () => harness.owners.list(captureAny(), after: any(named: 'after')),
          ).captured.first
          as PortfolioScope;

  testWidgets('danışman kendi kayıtlarını görür, davet düğmesi yoktur', (
    tester,
  ) async {
    await open(
      tester,
      owners: [
        ownerOf('w1'),
        ownerOf('w2', userId: 'm1'),
      ],
    );
    expect(scope(), const PortfolioScope(officeId: 'o1', agentId: 'u1'));
    expect(find.text('0533 123 45 67'), findsOneWidget);
    expect(find.text('0533 123 45 67 · Hesabı bağlı'), findsOneWidget);
    expect(find.byTooltip('Uygulamaya davet et'), findsNothing);
  });

  testWidgets('kayıt eklenir', (tester) async {
    await open(tester);
    expect(find.text('Henüz mal sahibi kaydı yok.'), findsOneWidget);
    await tester.tap(find.text('Mal sahibi ekle'));
    await tester.pumpAndSettle();

    final save = find.widgetWithText(FilledButton, 'Kaydet');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Ad soyad en az 3 karakter olmalı.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Hasan Kaya');
    await tester.enterText(find.byType(TextFormField).last, '05331234567');
    await tester.tap(save);
    await tester.pumpAndSettle();
    final added =
        verify(() => harness.owners.add(captureAny())).captured.single as Owner;
    expect((added.id, added.officeId, added.createdBy), ('w9', 'o1', 'u1'));
    expect((added.fullName, added.phone), ('Hasan Kaya', '05331234567'));
    expect(save, findsNothing);
  });

  testWidgets('düzenleme hatası formda kalır', (tester) async {
    await open(tester, owners: [ownerOf('w1')]);
    when(() => harness.owners.update(any(), scope: any(named: 'scope')))
        .thenThrow(AppException(AppErrorKind.network));
    await tester.tap(find.text('Hasan Kaya'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Hasan Kayaoğlu');
    await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);
    expect(find.text('Hasan Kayaoğlu'), findsOneWidget);
  });

  testWidgets('ofis yöneticisi kayıtlı kişiyi davet eder', (tester) async {
    final owner = ownerOf('w1');
    when(
      () => harness.invitations.inviteSavedOwner(
        id: any(named: 'id'),
        email: any(named: 'email'),
        owner: any(named: 'owner'),
      ),
    ).thenAnswer((_) async {});
    await open(tester, role: UserRole.officeOwner, owners: [owner]);
    expect(scope(), const PortfolioScope(officeId: 'o1'));
    await tester.tap(find.byTooltip('Uygulamaya davet et'));
    await tester.pumpAndSettle();
    expect(find.text('Hasan Kaya · 0533 123 45 67'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Hasan@example.com');
    await tester.tap(find.widgetWithText(FilledButton, 'Davet gönder'));
    await tester.pumpAndSettle();
    verify(
      () => harness.invitations.inviteSavedOwner(
        id: 'yeni',
        email: 'hasan@example.com',
        owner: owner,
      ),
    ).called(1);
  });
}
