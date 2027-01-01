import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/invitation.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/user_repository.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  final accept = find.widgetWithText(FilledButton, 'Kabul et');

  setUp(() => harness = SessionHarness());

  void whenReceived(List<Invitation> invitations) =>
      when(() => harness.invitations.received('ayse@example.com'))
          .thenAnswer((_) async => invitations);

  When<Future<void>> whenAccepted() =>
      when(() => harness.invitations.accept(any(), uid: any(named: 'uid')));

  Future<void> open(
    WidgetTester tester, {
    UserRole role = UserRole.customer,
    AccountType? accountType,
  }) async {
    await pumpSignedIn(
      tester,
      harness,
      account: verifiedAyse,
      role: role,
      accountType: accountType,
    );
    await tester.tap(find.textContaining('davetiniz var'));
    await tester.pumpAndSettle();
  }

  Future<void> confirmAccept(WidgetTester tester) async {
    await tester.tap(accept);
    await tester.pumpAndSettle();
    await tester.tap(accept.last);
    await tester.pumpAndSettle();
  }

  testWidgets('TS-31: doğrulanmamış müşteri davet görmez', (tester) async {
    when(harness.auth.refreshAccount).thenAnswer((_) async => ayse);
    whenReceived([invitationOf('i1')]);
    final router = await pumpSignedIn(tester, harness);
    expect(find.textContaining('davetiniz var'), findsNothing);
    expect(find.text('E-postanızı doğrulayın'), findsOneWidget);

    router.go('/my-invitations');
    await tester.pumpAndSettle();
    expect(find.text('E-postanızı doğrulayın'), findsOneWidget);
    expect(find.text('Yılmaz Emlak'), findsNothing);
    verifyNever(() => harness.invitations.received(any()));
  });

  testWidgets('TS-32: kabul edince danışman ana sayfası açılır', (
    tester,
  ) async {
    whenReceived([invitationOf('i1')]);
    whenAccepted().thenAnswer((_) async {
      harness.emit(
        UserFound(userOf(ayse, role: UserRole.agent, officeId: 'o1')),
      );
    });
    await open(tester, accountType: AccountType.agent);
    expect(find.text('Önerilen rol: Emlak danışmanı'), findsOneWidget);

    await tester.tap(accept);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Yılmaz Emlak ofisinde emlak danışmanı olacaksınız.'),
      findsOneWidget,
    );
    await tester.tap(accept.last);
    await tester.pumpAndSettle();

    verify(
      () => harness.invitations.accept(
        any(that: isA<Invitation>().having((i) => i.id, 'id', 'i1')),
        uid: 'u1',
      ),
    ).called(1);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    expect(find.text('Emlak danışmanı'), findsOneWidget);
    expect(find.text('Yılmaz Emlak'), findsOneWidget);
    expect(find.text('Ofis kur'), findsNothing);
    expect(find.text('Bu sayfaya erişiminiz yok.'), findsNothing);
  });

  testWidgets('TS-33: kabul anında iptal edilmişse liste yenilenir', (
    tester,
  ) async {
    whenReceived([invitationOf('i1')]);
    whenAccepted().thenAnswer((_) async {
      whenReceived([]);
      throw AppException.rule('Bu davet artık geçerli değil.');
    });
    await open(tester, accountType: AccountType.agent);
    await confirmAccept(tester);
    expect(find.text('Bu davet artık geçerli değil.'), findsOneWidget);
    expect(find.text('Size gelen davet yok.'), findsOneWidget);
  });

  testWidgets('BR-03: mal sahibi danışman davetini kabul edemez', (
    tester,
  ) async {
    whenReceived([invitationOf('i1')]);
    await open(tester, role: UserRole.propertyOwner);
    expect(find.text('Bu davet danışman hesabı içindir.'), findsOneWidget);
    expect(tester.widget<FilledButton>(accept).onPressed, isNull);
  });

  testWidgets(
    'BR-03: danışman mal sahibi davetini kabul edemez, reddedebilir',
    (tester) async {
      whenReceived([invitationOf('i1', role: UserRole.propertyOwner)]);
      await open(tester, accountType: AccountType.agent);
      expect(find.text('Bu davet müşteri hesabı içindir.'), findsOneWidget);
      expect(tester.widget<FilledButton>(accept).onPressed, isNull);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Reddet'))
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets('BR-02: mal sahibi ikinci ofisin davetini kabul eder', (
    tester,
  ) async {
    whenReceived([invitationOf('i1', role: UserRole.propertyOwner)]);
    whenAccepted().thenAnswer((_) async => whenReceived([]));
    await open(tester, role: UserRole.propertyOwner);
    await confirmAccept(tester);
    expect(find.text('Yılmaz Emlak davetini kabul ettiniz.'), findsOneWidget);
    expect(find.text('Size gelen davet yok.'), findsOneWidget);
  });

  testWidgets('davet onayla reddedilir', (tester) async {
    when(() => harness.invitations.reject('i1', uid: 'u1'))
        .thenAnswer((_) async => whenReceived([]));
    whenReceived([invitationOf('i1')]);
    await open(tester);
    await tester.tap(find.text('Reddet'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Daveti reddet'));
    await tester.pumpAndSettle();
    expect(find.text('Davet reddedildi.'), findsOneWidget);
    expect(find.text('Size gelen davet yok.'), findsOneWidget);
  });

  testWidgets('TS-36: hata yeniden denenir, çevrimdışı düğmeler kapanır', (
    tester,
  ) async {
    whenReceived([invitationOf('i1')]);
    await open(tester, accountType: AccountType.agent);
    harness.online.add(false);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(accept).onPressed, isNull);

    when(() => harness.invitations.received(any()))
        .thenThrow(AppException(AppErrorKind.network));
    await tester.tap(find.byTooltip('Yenile'));
    await tester.pumpAndSettle();
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);

    whenReceived([invitationOf('i1')]);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Yılmaz Emlak'), findsOneWidget);
  });

  testWidgets('gelen davetler profilden de açılır', (tester) async {
    await pumpSignedIn(tester, harness, account: verifiedAyse);
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Gelen davetler'));
    await tester.tap(find.text('Gelen davetler'));
    await tester.pumpAndSettle();
    expect(find.text('Size gelen davet yok.'), findsOneWidget);
  });
}
