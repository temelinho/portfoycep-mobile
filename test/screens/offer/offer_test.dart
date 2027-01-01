import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/app_notification.dart';
import 'package:portfoycep/models/offer.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/widgets/section_heading.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

void main() {
  const propertyId = '10000001';
  late SessionHarness harness;
  setUp(() => harness = SessionHarness());

  Future<void> open(
    WidgetTester tester,
    String location, {
    required UserRole role,
  }) async {
    final router = await pumpSignedIn(
      tester,
      harness,
      role: role,
      officeId: role == UserRole.agent || role == UserRole.officeOwner
          ? 'o1'
          : null,
      ownerIds: role == UserRole.propertyOwner ? ['w1'] : const [],
    );
    router.push(location).ignore();
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  List<NewNotification> sent() =>
      verify(() => harness.notifications.send(captureAny())).captured
          .cast<NewNotification>();

  When<Future<Offer>> whenMoved() => when(
    () => harness.offers.move(
      any(),
      any(),
      actor: any(named: 'actor'),
      amount: any(named: 'amount'),
      note: any(named: 'note'),
    ),
  );

  void verifyMoved(OfferAction action, {int? amount, String? note}) => verify(
    () => harness.offers.move(
      any(),
      action,
      actor: any(named: 'actor'),
      amount: amount,
      note: note,
    ),
  ).called(1);

  group('TS-77: teklif verme', () {
    When<Future<Offer>> whenMade() => when(
      () => harness.offers.make(
        any(),
        customer: any(named: 'customer'),
        amount: any(named: 'amount'),
        note: any(named: 'note'),
      ),
    );

    testWidgets('tutar ve notla gönderilir, düğme değişir', (tester) async {
      final mine = offerOf(customerId: 'u1', agentId: 'a1');
      whenMade().thenAnswer((_) async => mine);
      await open(
        tester,
        AppRoutes.propertyPath(propertyId),
        role: UserRole.customer,
      );
      await tap(tester, find.text('Teklif ver'));
      expect(find.text('İlan fiyatı: 4.250.000 TL'), findsOneWidget);
      await tap(tester, find.text('Teklif ver').last);
      verifyNever(
        () => harness.offers.make(
          any(),
          customer: any(named: 'customer'),
          amount: any(named: 'amount'),
          note: any(named: 'note'),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tutar'),
        '3900000',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Not (isteğe bağlı)'),
        'Peşin',
      );
      when(() => harness.offers.find(propertyId, 'u1'))
          .thenAnswer((_) async => mine);
      await tap(tester, find.text('Teklif ver').last);
      verify(
        () => harness.offers.make(
          any(),
          customer: any(named: 'customer'),
          amount: 3900000,
          note: 'Peşin',
        ),
      ).called(1);
      expect(find.text('Teklifiniz gönderildi.'), findsOneWidget);
      expect(
        {for (final n in sent()) n.recipientId: n.type},
        {
          'a1': NotificationType.offerReceived,
          'w1': NotificationType.offerReceived,
        },
      );
      expect(find.text('Teklif ver'), findsNothing);
      expect(find.text('Teklifimi gör'), findsOneWidget);
    });

    testWidgets('BR-10: hata formda kalır', (tester) async {
      whenMade().thenAnswer(
        (_) async => throw AppException.rule('Zaten açık teklifiniz var.'),
      );
      await open(
        tester,
        AppRoutes.propertyPath(propertyId),
        role: UserRole.customer,
      );
      await tap(tester, find.text('Teklif ver'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tutar'),
        '100',
      );
      await tap(tester, find.text('Teklif ver').last);
      expect(find.text('Zaten açık teklifiniz var.'), findsOneWidget);
    });

    testWidgets('sonuçlanan tekliften sonra yeniden verilir', (tester) async {
      when(() => harness.offers.find(propertyId, 'u1')).thenAnswer(
        (_) async => offerOf(customerId: 'u1', status: OfferStatus.rejected),
      );
      await open(
        tester,
        AppRoutes.propertyPath(propertyId),
        role: UserRole.customer,
      );
      expect(find.text('Teklif ver'), findsOneWidget);
    });
  });

  group('TS-78: role ve duruma göre düğmeler', () {
    List<String> buttons(WidgetTester tester) => [
      for (final label in const [
        'Karşı teklif',
        'Kabul et',
        'İlan yayında değil',
        'Yeni tutar öner',
        'Onayla',
      ])
        if (find.widgetWithText(FilledButton, label).evaluate().isNotEmpty ||
            find.widgetWithText(OutlinedButton, label).evaluate().isNotEmpty)
          label,
    ];

    Future<void> openOffer(
      WidgetTester tester,
      UserRole role, {
      OfferStatus status = OfferStatus.pending,
      List<OfferEvent> history = const [],
    }) async {
      final offer = offerOf(
        status: status,
        agentId: role == UserRole.agent ? 'u1' : 'a1',
        customerId: role == UserRole.customer ? 'u1' : 'm1',
      );
      when(() => harness.offers.read(offer.id)).thenAnswer((_) async => offer);
      when(() => harness.offers.history(offer.id))
          .thenAnswer((_) async => history);
      await open(tester, AppRoutes.offerPath(offer.id), role: role);
    }

    const pending = OfferStatus.pending;
    const countered = OfferStatus.countered;
    for (final (role, status, expected, menu) in [
      (UserRole.agent, pending, ['Karşı teklif', 'Kabul et'], 'Teklifi reddet'),
      (UserRole.agent, countered, <String>[], 'Teklifi reddet'),
      (UserRole.agent, OfferStatus.accepted, <String>[], null),
      (UserRole.customer, pending, <String>[], 'Teklifi geri çek'),
      (
        UserRole.customer,
        countered,
        ['Yeni tutar öner', 'Onayla'],
        'Teklifi geri çek',
      ),
      (UserRole.customer, OfferStatus.rejected, <String>[], null),
      (UserRole.officeOwner, pending, <String>[], null),
      (UserRole.propertyOwner, pending, <String>[], null),
    ]) {
      testWidgets('${role.label}, ${status.label}: $expected, $menu', (
        tester,
      ) async {
        await openOffer(tester, role, status: status);
        expect(buttons(tester), expected);
        if (menu == null) {
          expect(find.byTooltip('Diğer işlemler'), findsNothing);
        } else {
          await tap(tester, find.byTooltip('Diğer işlemler'));
          expect(find.text(menu), findsOneWidget);
        }
      });
    }

    testWidgets('mal sahibi müşterinin bilgisini görmez', (tester) async {
      await openOffer(tester, UserRole.propertyOwner);
      verifyNever(() => harness.offers.readContact(any()));
      expect(find.text('Can Er'), findsNothing);
    });

    testWidgets('FR-OFR-04: geçmiş ve son onay uyarısı', (tester) async {
      await openOffer(
        tester,
        UserRole.customer,
        history: [
          OfferEvent(
            action: OfferAction.counter,
            amount: 4100000,
            createdAt: DateTime.utc(2026, 12, 22, 11),
          ),
          OfferEvent(
            action: OfferAction.approveCounter,
            amount: 4100000,
            createdAt: DateTime.utc(2026, 12, 22, 12),
          ),
        ],
      );
      expect(find.text('Danışmanın son onayı bekleniyor.'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Müşteri karşı teklifi onayladı'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining('4.100.000 TL'), findsWidgets);
    });

    testWidgets('danışman karşı teklif verir', (tester) async {
      whenMoved().thenAnswer(
        (_) async => offerOf(status: countered, eventCount: 2),
      );
      await openOffer(tester, UserRole.agent);
      await tap(tester, find.text('Karşı teklif'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tutar'),
        '4100000',
      );
      await tap(tester, find.text('Karşı teklif ver').last);
      verifyMoved(OfferAction.counter, amount: 4100000);
      expect({for (final n in sent()) n.recipientId}, {'m1', 'w1'});
    });

    testWidgets('müşteri karşı teklifi onaylar', (tester) async {
      whenMoved().thenAnswer((_) async => offerOf(eventCount: 3));
      await openOffer(tester, UserRole.customer, status: countered);
      await tap(tester, find.text('Onayla'));
      await tap(tester, find.text('Onayla').last);
      verifyMoved(OfferAction.approveCounter);
      expect(sent().first.type, NotificationType.offerApproved);
    });

    testWidgets('danışman gerekçeyle reddeder', (tester) async {
      whenMoved().thenAnswer(
        (_) async => offerOf(status: OfferStatus.rejected, eventCount: 2),
      );
      await openOffer(tester, UserRole.agent);
      await tap(tester, find.byTooltip('Diğer işlemler'));
      await tap(tester, find.text('Teklifi reddet'));
      await tester.enterText(find.byType(TextFormField), 'Tutar düşük');
      await tap(tester, find.text('Reddet'));
      verifyMoved(OfferAction.reject, note: 'Tutar düşük');
    });

    testWidgets('BR-12: kabul penceresi sonuçları söyler', (tester) async {
      when(() => harness.offers.openOf(any(), any()))
          .thenAnswer((_) async => [offerOf(), offerOf(customerId: 'm2')]);
      when(() => harness.appointments.openOf(any(), any()))
          .thenAnswer((_) async => [appointmentOf('r1'), appointmentOf('r2')]);
      when(
        () => harness.offers.accept(any(), any(), actor: any(named: 'actor')),
      ).thenAnswer((_) async => offerOf(status: OfferStatus.accepted));
      when(() => harness.offers.closeWithProperty(any()))
          .thenAnswer((_) async => true);
      when(() => harness.appointments.cancel(any(), any(), any()))
          .thenAnswer((_) async {});
      await openOffer(tester, UserRole.agent);
      await tap(tester, find.text('Kabul et'));
      expect(
        find.text(
          '3.900.000 TL kabul edilecek. İlan satıldı olacak ve yayından '
          'kalkacak. 1 açık teklif reddedilecek, 2 randevu iptal edilecek.',
        ),
        findsOneWidget,
      );
      when(() => harness.properties.readIfVisible(propertyId)).thenAnswer(
        (_) async => propertyOf(propertyId, status: PropertyStatus.sold),
      );
      await tap(tester, find.text('Kabul et').last);
      verify(
        () => harness.offers.accept(any(), any(), actor: any(named: 'actor')),
      ).called(1);
      verify(() => harness.offers.closeWithProperty(any())).called(2);
      verify(() => harness.appointments.cancel(any(), any(), any())).called(2);
      expect(find.text('Teklif kabul edildi.'), findsOneWidget);
    });

    testWidgets('BR-14: pasif ilanda kabul kapalıdır', (tester) async {
      when(() => harness.properties.readIfVisible(propertyId)).thenAnswer(
        (_) async => propertyOf(propertyId, status: PropertyStatus.passive),
      );
      await openOffer(tester, UserRole.agent);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'İlan yayında değil'),
      );
      expect(button.onPressed, isNull);
    });
  });

  group('TS-79: liste ve ana sayfa', () {
    testWidgets('danışman açık teklifini görür, sekme değişir', (tester) async {
      when(
        () => harness.offers.list(
          any(),
          isOpen: true,
          after: any(named: 'after'),
        ),
      ).thenAnswer((_) async => ResultPage([offerOf()]));
      await pumpSignedIn(tester, harness, role: UserRole.agent, officeId: 'o1');
      await tester.tap(find.text('Teklifler'));
      await tester.pumpAndSettle();
      expect(find.text('3.900.000 TL'), findsOneWidget);
      expect(find.text('Sıra sizde'), findsOneWidget);
      await tap(tester, find.text('Sonuçlanan'));
      expect(find.text('Sonuçlanan teklif yok.'), findsOneWidget);
      await tap(tester, find.text('Açık'));
      await tap(tester, find.text('3.900.000 TL'));
      expect(find.text('Teklif'), findsOneWidget);
    });

    testWidgets('müşteri ana sayfadan bütün tekliflerini açar', (tester) async {
      await pumpSignedIn(tester, harness, role: UserRole.customer);
      await tester.scrollUntilVisible(
        find.text('Açık teklifler'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      final heading = find.widgetWithText(SectionHeading, 'Açık teklifler');
      final all = find.descendant(of: heading, matching: find.text('Tümü'));
      await tap(tester, all);
      expect(find.text('Açık teklif yok.'), findsOneWidget);
      expect(find.text('İlanlara bak'), findsOneWidget);
    });
  });
}
