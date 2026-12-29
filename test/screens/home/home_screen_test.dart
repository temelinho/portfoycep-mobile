import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/auth_account.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/widgets/offline_banner.dart';

import '../../support/app_tester.dart';
import '../../support/session_harness.dart';

const _verified = AuthAccount(
  uid: 'u1',
  email: 'ayse@example.com',
  emailVerified: true,
);

void main() {
  late SessionHarness harness;
  final band = find.text('E-postanızı doğrulayın');

  setUp(() {
    harness = SessionHarness();
    when(harness.auth.refreshAccount).thenAnswer((_) async => ayse);
  });

  testWidgets('doğrulanmış kullanıcıda bant yoktur', (tester) async {
    await pumpSignedIn(tester, harness, account: _verified);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    expect(find.text('Müşteri'), findsOneWidget);
    expect(band, findsNothing);
  });

  testWidgets('bant yalnızca müşterinin ana sayfasındadır', (tester) async {
    await pumpSignedIn(tester, harness, role: UserRole.agent);
    expect(find.text('Emlak danışmanı'), findsOneWidget);
    expect(band, findsNothing);
  });

  testWidgets('Doğruladım: önce uyarır, doğrulanınca bant kalkar', (
    tester,
  ) async {
    await pumpSignedIn(tester, harness);
    expect(band, findsOneWidget);

    await tester.tap(find.text('Doğruladım'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('E-postanız henüz doğrulanmamış.'),
      findsOneWidget,
    );

    when(harness.auth.refreshAccount).thenAnswer((_) async {
      harness.accounts.add(_verified);
      return _verified;
    });
    await tester.tap(find.text('Doğruladım'));
    await tester.pumpAndSettle();
    expect(find.text('E-postanız doğrulandı.'), findsOneWidget);
    expect(band, findsNothing);
  });

  testWidgets('Yeniden gönder sonrası kalan süre düğmede yazar', (
    tester,
  ) async {
    DateTime? sentAt;
    when(() => harness.auth.verificationSentAt).thenAnswer((_) => sentAt);
    when(harness.auth.sendVerificationEmail)
        .thenAnswer((_) async => sentAt = DateTime.now());
    await pumpSignedIn(tester, harness);

    await tester.tap(find.text('Yeniden gönder'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Doğrulama e-postası gönderildi.'), findsOneWidget);
    final button = find.ancestor(
      of: find.textContaining('Yeniden gönder ('),
      matching: find.byType(TextButton),
    );
    expect(tester.widget<TextButton>(button).onPressed, isNull);
    // Removes the page, which stops the countdown.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('gönderme hatası Türkçe gösterilir', (tester) async {
    when(harness.auth.sendVerificationEmail)
        .thenThrow(AppException(AppErrorKind.tooManyRequests));
    await pumpSignedIn(tester, harness);
    await tester.tap(find.text('Yeniden gönder'));
    await tester.pumpAndSettle();
    expect(
      find.text('Çok fazla deneme yapıldı, biraz bekleyin.'),
      findsOneWidget,
    );
  });

  testWidgets('uygulamaya dönünce sessizce denetlenir', (tester) async {
    await pumpSignedIn(tester, harness);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    verify(harness.auth.refreshAccount).called(1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('NFR-05: bağlantı kesilince uyarı çıkar, düğmeler kapanır', (
    tester,
  ) async {
    await pumpSignedIn(tester, harness);
    expect(find.byType(OfflineBanner), findsNothing);

    harness.online.add(false);
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);
    final check = find.widgetWithText(TextButton, 'Doğruladım');
    expect(tester.widget<TextButton>(check).onPressed, isNull);

    harness.online.add(true);
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsNothing);
    expect(tester.widget<TextButton>(check).onPressed, isNotNull);
  });
}
