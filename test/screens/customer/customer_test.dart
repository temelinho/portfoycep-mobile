import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/customer.dart';
import 'package:portfoycep/models/user_role.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  setUp(() => harness = SessionHarness());

  Future<void> open(
    WidgetTester tester,
    String location, {
    UserRole role = UserRole.agent,
  }) async {
    final router = await pumpSignedIn(
      tester,
      harness,
      role: role,
      officeId: 'o1',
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

  Customer added() =>
      verify(() => harness.customers.add(captureAny())).captured.single
          as Customer;

  group('TS-84: müşteri defteri', () {
    testWidgets('boş listeden müşteri eklenir, liste yenilenir', (
      tester,
    ) async {
      await open(tester, AppRoutes.customers);
      expect(find.text('Henüz müşteri kaydı yok.'), findsOneWidget);
      await tap(tester, find.text('Müşteri ekle'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ad soyad'),
        'Can Er',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Telefon'),
        '05351234567',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'E-posta (isteğe bağlı)'),
        'can',
      );
      await tap(tester, find.text('Kaydet'));
      expect(find.text('Geçerli bir e-posta adresi yazın.'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'E-posta (isteğe bağlı)'),
        '',
      );
      when(() => harness.customers.list(any(), after: any(named: 'after')))
          .thenAnswer((_) async => ResultPage([customerOf('yeni')]));
      await tap(tester, find.text('Kaydet'));

      final customer = added();
      expect(customer.agentId, 'u1');
      expect(customer.officeId, 'o1');
      expect(customer.userId, isNull);
      expect(customer.email, isNull);
      expect(find.text('Can Er'), findsOneWidget);
    });

    testWidgets('ayrıntıda randevu, teklif ve notlar görünür; not eklenir', (
      tester,
    ) async {
      final customer = customerOf('u1_m1', userId: 'm1');
      when(() => harness.customers.read('u1_m1'))
          .thenAnswer((_) async => customer);
      when(() => harness.customers.notes('u1_m1')).thenAnswer(
        (_) async => [
          CustomerNote(
            id: 'n1',
            text: 'Merkezde arıyor',
            createdAt: DateTime.utc(2026, 12, 22, 11),
          ),
        ],
      );
      when(() => harness.appointments.ofCustomer(customer))
          .thenAnswer((_) async => [appointmentOf('r1')]);
      when(() => harness.offers.ofCustomer(customer))
          .thenAnswer((_) async => [offerOf()]);
      when(
        () => harness.customers.addNote(
          any(),
          noteId: any(named: 'noteId'),
          text: any(named: 'text'),
          createdBy: any(named: 'createdBy'),
        ),
      ).thenAnswer((_) async {});
      when(() => harness.customers.deleteNote(any(), any()))
          .thenAnswer((_) async {});

      await open(tester, AppRoutes.customerPath('u1_m1'));
      expect(find.text('Merkezde arıyor'), findsOneWidget);
      await tap(tester, find.text('Not ekle'));
      await tester.enterText(find.byType(TextFormField), 'Yarın aranacak');
      await tap(tester, find.text('Kaydet'));
      verify(
        () => harness.customers.addNote(
          'u1_m1',
          noteId: 'n9',
          text: 'Yarın aranacak',
          createdBy: 'u1',
        ),
      ).called(1);

      await tap(tester, find.byTooltip('Notu sil'));
      await tap(tester, find.text('Sil'));
      verify(() => harness.customers.deleteNote('u1_m1', 'n1')).called(1);

      await tester.scrollUntilVisible(find.text('3.900.000 TL'), 200);
      expect(find.text('Teklifler'), findsWidgets);
    });

    testWidgets('ofis yöneticisi yalnızca okur', (tester) async {
      when(() => harness.customers.read('c1'))
          .thenAnswer((_) async => customerOf('c1', agentId: 'a1'));
      await open(
        tester,
        AppRoutes.customerPath('c1'),
        role: UserRole.officeOwner,
      );
      expect(find.text('Can Er'), findsOneWidget);
      expect(find.text('Not ekle'), findsNothing);
      expect(find.byTooltip('Düzenle'), findsNothing);
      expect(
        find.textContaining('Bu müşteri uygulamayı kullanmıyor'),
        findsOneWidget,
      );
    });
  });

  group('TS-85: randevu ve tekliften müşteri ekleme', () {
    for (final (name, location) in [
      ('randevu', AppRoutes.appointmentPath('r1')),
      ('teklif', AppRoutes.offerPath('10000001_m1')),
    ]) {
      testWidgets('$name sayfasından eklenir', (tester) async {
        when(() => harness.appointments.read(any()))
            .thenAnswer((_) async => appointmentOf('r1', agentId: 'u1'));
        when(() => harness.offers.read(any()))
            .thenAnswer((_) async => offerOf(agentId: 'u1'));
        await open(tester, location);
        await tester.scrollUntilVisible(find.text('Müşterilerime ekle'), 200);
        await tap(tester, find.text('Müşterilerime ekle'));
        final customer = added();
        expect(customer.id, 'u1_m1');
        expect(customer.userId, 'm1');
        expect(customer.fullName, 'Can Er');
        expect(find.text('Müşteri kaydını aç'), findsOneWidget);
      });
    }

    testWidgets('ofis yöneticisinde bağlantı yoktur', (tester) async {
      await open(
        tester,
        AppRoutes.appointmentPath('r1'),
        role: UserRole.officeOwner,
      );
      expect(find.text('Müşterilerime ekle'), findsNothing);
      verifyNever(() => harness.customers.find(any()));
    });
  });
}
