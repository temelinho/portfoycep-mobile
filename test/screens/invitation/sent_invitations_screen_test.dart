import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/invitation.dart';
import 'package:portfoycep/models/mail_result.dart';
import 'package:portfoycep/models/owner.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/widgets/offline_banner.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  final sendButton = find.widgetWithText(FilledButton, 'Davet gönder');

  setUp(() => harness = SessionHarness());

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  void whenSent({
    List<Invitation> pending = const [],
    List<Invitation> answered = const [],
  }) {
    for (final (isPending, items) in [(true, pending), (false, answered)]) {
      when(
        () => harness.invitations.sent(
          'o1',
          isPending: isPending,
          after: any(named: 'after'),
        ),
      ).thenAnswer((_) async => ResultPage(items));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await pumpSignedIn(
      tester,
      harness,
      role: UserRole.officeOwner,
      officeId: 'o1',
    );
    await tester.scrollUntilVisible(find.text('Bekleyen davet'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bekleyen davet'));
    await tester.pumpAndSettle();
  }

  When<Future<void>> whenInviteAgent() => when(
    () => harness.invitations.inviteAgent(
      id: any(named: 'id'),
      officeId: any(named: 'officeId'),
      email: any(named: 'email'),
    ),
  );

  testWidgets('ana sayfada bekleyen davet sayısı yazar, dönünce yenilenir', (
    tester,
  ) async {
    when(() => harness.invitations.countPending('o1'))
        .thenAnswer((_) async => 2);
    await open(tester);
    when(() => harness.invitations.countPending('o1'))
        .thenAnswer((_) async => 3);
    await tester.tap(find.text('Ana sayfa'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('FR-OFF-03: danışman davet edilir, haber vermesi istenir', (
    tester,
  ) async {
    whenInviteAgent().thenAnswer((_) async {});
    await open(tester);
    expect(find.text('Bekleyen davet yok.'), findsOneWidget);

    await tester.tap(find.text('Davet oluştur'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kendisine haber verin.'), findsOneWidget);
    await tester.enterText(field('E-posta'), ' Ali@Example.com ');
    whenSent(pending: [invitationOf('i1')]);
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    verify(
      () => harness.invitations.inviteAgent(
        id: 'yeni',
        officeId: 'o1',
        email: 'ali@example.com',
      ),
    ).called(1);
    expect(sendButton, findsNothing);
    expect(find.textContaining('Kendisine haber verin.'), findsOneWidget);
    expect(find.text('ali@example.com'), findsOneWidget);
    expect(find.text('Emlak danışmanı · 22 Ara 14.00'), findsOneWidget);
    expect(find.text('Beklemede'), findsOneWidget);
  });

  for (final (result, message) in [
    (MailResult.sent, 'Davet gönderildi, e-posta iletildi.'),
    (
      MailResult.failed,
      'Davet oluşturuldu ama e-posta gönderilemedi. Kendisine haber verin.',
    ),
  ]) {
    testWidgets('TS-44: e-posta ${result.name}: davet oluşur, sonuç yazar', (
      tester,
    ) async {
      harness.whenMailed(result);
      whenInviteAgent().thenAnswer((_) async {});
      await open(tester);
      await tester.tap(find.text('Davet et'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Kendisine e-posta gönderilir.'),
        findsOneWidget,
      );
      await tester.enterText(field('E-posta'), 'ali@example.com');
      whenSent(pending: [invitationOf('i1')]);
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      verify(() => harness.mail.sendInvitation('yeni')).called(1);
      expect(find.text(message), findsOneWidget);
      expect(find.text('Beklemede'), findsOneWidget);
    });
  }

  testWidgets('davet oluşmazsa e-posta istenmez', (tester) async {
    harness.whenMailed(MailResult.sent);
    whenInviteAgent().thenThrow(AppException(AppErrorKind.network));
    await open(tester);
    await tester.tap(find.text('Davet et'));
    await tester.pumpAndSettle();
    await tester.enterText(field('E-posta'), 'ali@example.com');
    await tester.tap(sendButton);
    await tester.pumpAndSettle();
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);
    verifyNever(() => harness.mail.sendInvitation(any()));
  });

  testWidgets('mal sahibinde ad ve telefon da istenir (K26)', (tester) async {
    registerFallbackValue(
      const Owner(id: '', officeId: '', createdBy: '', fullName: '', phone: ''),
    );
    when(
      () => harness.invitations.inviteNewOwner(
        id: any(named: 'id'),
        email: any(named: 'email'),
        owner: any(named: 'owner'),
      ),
    ).thenAnswer((_) async {});
    await open(tester);
    await tester.tap(find.text('Davet et'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mal sahibi'));
    await tester.pumpAndSettle();
    await tester.enterText(field('E-posta'), 'hasan@example.com');
    await tester.ensureVisible(sendButton);
    await tester.tap(sendButton);
    await tester.pumpAndSettle();
    expect(find.text('Ad soyad en az 3 karakter olmalı.'), findsOneWidget);

    await tester.enterText(field('Ad soyad'), 'Hasan Kaya');
    await tester.enterText(field('Telefon'), '05331234567');
    await tester.pumpAndSettle();
    await tester.ensureVisible(sendButton);
    await tester.tap(sendButton);
    await tester.pumpAndSettle();
    final owner =
        verify(
              () => harness.invitations.inviteNewOwner(
                id: 'yeni',
                email: 'hasan@example.com',
                owner: captureAny(named: 'owner'),
              ),
            ).captured.single
            as Owner;
    expect(owner.fullName, 'Hasan Kaya');
    expect(owner.phone, '05331234567');
    expect(owner.officeId, 'o1');
    expect(owner.createdBy, 'u1');
  });

  testWidgets('TS-30: hatalı adres, kendi adresi ve bekleyen davet', (
    tester,
  ) async {
    whenInviteAgent().thenThrow(
      AppException.rule('Bu adrese bekleyen bir davetiniz var.'),
    );
    await open(tester);
    await tester.tap(find.text('Davet et'));
    await tester.pumpAndSettle();

    for (final (address, message) in [
      ('ali', 'Geçerli bir e-posta adresi yazın.'),
      ('AYSE@example.com', 'Kendi adresinizi davet edemezsiniz.'),
      ('ali@example.com', 'Bu adrese bekleyen bir davetiniz var.'),
    ]) {
      await tester.enterText(field('E-posta'), address);
      await tester.tap(sendButton);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(sendButton, findsOneWidget);
    }
    whenInviteAgent().thenAnswer((_) async {});
    verify(
      () => harness.invitations.inviteAgent(
        id: any(named: 'id'),
        officeId: any(named: 'officeId'),
        email: any(named: 'email'),
      ),
    ).called(1);
  });

  testWidgets('FR-OFF-05: davet onayla iptal edilir', (tester) async {
    when(() => harness.invitations.cancel('i1')).thenAnswer((_) async {});
    whenSent(pending: [invitationOf('i1')]);
    await open(tester);
    await tester.tap(find.text('İptal et'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    verifyNever(() => harness.invitations.cancel(any()));

    await tester.tap(find.text('İptal et'));
    await tester.pumpAndSettle();
    whenSent();
    await tester.tap(find.widgetWithText(FilledButton, 'Daveti iptal et'));
    await tester.pumpAndSettle();
    expect(find.text('Davet iptal edildi.'), findsOneWidget);
    expect(find.text('Bekleyen davet yok.'), findsOneWidget);
  });

  testWidgets('sonuçlanan davetlerde yalnızca olumsuz olan yinelenir', (
    tester,
  ) async {
    harness.whenMailed(MailResult.sent);
    final rejected = invitationOf('i1', status: InvitationStatus.rejected);
    registerFallbackValue(rejected);
    when(
      () => harness.invitations.sendAgain(
        id: any(named: 'id'),
        invitation: any(named: 'invitation'),
      ),
    ).thenAnswer((_) async {});
    whenSent(
      answered: [
        rejected,
        invitationOf(
          'i2',
          status: InvitationStatus.accepted,
          email: 'veli@example.com',
        ),
      ],
    );
    await open(tester);
    await tester.tap(find.text('Sonuçlanan'));
    await tester.pumpAndSettle();
    expect(find.text('Reddedildi'), findsOneWidget);
    expect(find.text('Kabul edildi'), findsOneWidget);

    await tester.tap(find.text('Yeniden davet et'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Yeniden davet et'));
    await tester.pumpAndSettle();
    verify(
      () => harness.invitations.sendAgain(id: 'yeni', invitation: rejected),
    ).called(1);
    verify(() => harness.mail.sendInvitation('yeni')).called(1);
    expect(find.text('Davet gönderildi, e-posta iletildi.'), findsOneWidget);
  });

  testWidgets('TS-36: hata yeniden denenir, çevrimdışı düğmeler kapanır', (
    tester,
  ) async {
    when(
      () => harness.invitations.sent(
        any(),
        isPending: any(named: 'isPending'),
        after: any(named: 'after'),
      ),
    ).thenThrow(AppException(AppErrorKind.network));
    await open(tester);
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);

    whenSent(pending: [invitationOf('i1')]);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    final cancel = find.widgetWithText(TextButton, 'İptal et');
    expect(tester.widget<TextButton>(cancel).onPressed, isNotNull);

    harness.online.add(false);
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(tester.widget<TextButton>(cancel).onPressed, isNull);
    expect(find.text('Davet et'), findsNothing);
  });

  testWidgets('sona gelince sonraki sayfa okunur', (tester) async {
    Invitation at(int index) =>
        invitationOf('i$index', email: 'kisi$index@example.com');
    when(() => harness.invitations.sent('o1', isPending: true)).thenAnswer(
      (_) async => ResultPage([for (var i = 0; i < 20; i++) at(i)], next: 'x'),
    );
    when(() => harness.invitations.sent('o1', isPending: true, after: 'x'))
        .thenAnswer((_) async => ResultPage([at(20)]));
    await open(tester);
    await tester.scrollUntilVisible(
      find.text('kisi20@example.com'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('kisi20@example.com'), findsOneWidget);
  });
}
