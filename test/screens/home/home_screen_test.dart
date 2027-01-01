import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';

import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/screens/home/latest_properties_section.dart';
import 'package:portfoycep/screens/home/next_appointments_section.dart';
import 'package:portfoycep/screens/home/open_offers_section.dart';
import 'package:portfoycep/widgets/offline_banner.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  final band = find.text('E-postanızı doğrulayın');

  setUp(() {
    harness = SessionHarness();
    when(harness.auth.refreshAccount).thenAnswer((_) async => ayse);
  });

  testWidgets('doğrulanmış kullanıcıda bant yoktur', (tester) async {
    await pumpSignedIn(tester, harness, account: verifiedAyse);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    expect(find.text('Müşteri'), findsOneWidget);
    expect(band, findsNothing);
  });

  testWidgets('bant yalnızca müşterinin ana sayfasındadır', (tester) async {
    await pumpSignedIn(tester, harness, role: UserRole.agent, officeId: 'o1');
    expect(find.text('Emlakçı'), findsOneWidget);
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
      harness.accounts.add(verifiedAyse);
      return verifiedAyse;
    });
    // The message covers the button for a while.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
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

  group('ofis bölümü', () {
    testWidgets('ofis okunamazsa yalnızca o bölüm hata gösterir', (
      tester,
    ) async {
      when(() => harness.offices.read(any()))
          .thenThrow(AppException(AppErrorKind.network));
      await pumpSignedIn(
        tester,
        harness,
        role: UserRole.officeOwner,
        officeId: 'o1',
      );
      expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);
      expect(find.text('Ofis yöneticisi'), findsOneWidget);

      when(() => harness.offices.read('o1'))
          .thenAnswer((_) async => yilmazEmlak);
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('Yılmaz Emlak'), findsOneWidget);
    });

    testWidgets('emlakçı ofisini görür, düzenleyemez', (tester) async {
      await pumpSignedIn(tester, harness, role: UserRole.agent, officeId: 'o1');
      await tester.tap(find.text('Yılmaz Emlak'));
      await tester.pumpAndSettle();
      expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    });

    testWidgets('K12: izinler okunamazsa düğme gizlenir, hata yazar', (
      tester,
    ) async {
      when(() => harness.roles.permissionsOf(any()))
          .thenThrow(AppException(AppErrorKind.network));
      await pumpSignedIn(tester, harness, accountType: AccountType.officeOwner);
      expect(find.text('Ofis kur'), findsNothing);

      when(() => harness.roles.permissionsOf(any()))
          .thenAnswer((_) async => permissionsOf(UserRole.customer));
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('Ofis kur'), findsOneWidget);
    });
  });

  group('TS-43: ofisi olmayan hesabın ana sayfası', () {
    final found = find.text('Ofis kur');
    final waiting = find.text('Ofisinizden davet bekleniyor');

    testWidgets('ofis yöneticisi yalnızca ofis kurar', (tester) async {
      await pumpSignedIn(tester, harness, accountType: AccountType.officeOwner);
      expect(found, findsOneWidget);
      expect(find.text('Ofis yöneticisi'), findsOneWidget);
      expect(waiting, findsNothing);
      expect(band, findsNothing);
    });

    testWidgets('emlakçı davet bekler, ofis kuramaz', (tester) async {
      await pumpSignedIn(
        tester,
        harness,
        account: verifiedAyse,
        accountType: AccountType.agent,
      );
      expect(waiting, findsOneWidget);
      expect(find.text('Emlakçı'), findsOneWidget);
      expect(found, findsNothing);
      // TS-93
      expect(find.byType(NextAppointmentsSection), findsNothing);
      expect(find.byType(OpenOffersSection), findsNothing);
      expect(find.text('Taleplerim'), findsNothing);
      expect(find.byType(LatestPropertiesSection), findsOneWidget);
    });

    testWidgets('müşteri ikisini de görmez', (tester) async {
      await pumpSignedIn(tester, harness, account: verifiedAyse);
      expect(find.text('Müşteri'), findsOneWidget);
      expect(found, findsNothing);
      expect(waiting, findsNothing);
      expect(find.byType(NextAppointmentsSection), findsOneWidget);
      expect(find.text('Taleplerim'), findsOneWidget);
    });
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
