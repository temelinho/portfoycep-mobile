import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/core/utils/appointment_times.dart';
import 'package:portfoycep/core/utils/formatters.dart';
import 'package:portfoycep/models/app_notification.dart';
import 'package:portfoycep/models/appointment.dart';
import 'package:portfoycep/models/property.dart';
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

  NewNotification sent() =>
      verify(() => harness.notifications.send(captureAny())).captured.single
          as NewNotification;

  group('TS-68: gün ve saat seçimi', () {
    When<Future<void>> whenRequested() => when(
      () => harness.appointments.request(
        id: any(named: 'id'),
        property: any(named: 'property'),
        customer: any(named: 'customer'),
        startAt: any(named: 'startAt'),
      ),
    );
    final day = AppointmentTimes.days(DateTime.now())[2];
    final ten = AppointmentTimes.startsOf(day)[1];

    setUp(() {
      when(harness.appointments.newId).thenReturn('r9');
      whenRequested().thenAnswer((_) async {});
    });

    Future<void> openForm(WidgetTester tester) async {
      await open(
        tester,
        AppRoutes.propertyPath('10000001'),
        role: UserRole.customer,
      );
      await tap(tester, find.text('Randevu iste'));
      final (weekday, date) = Formatters.shortDay(day);
      await tap(tester, find.text('$weekday, $date'));
    }

    testWidgets('müşteri ilandan randevu ister', (tester) async {
      await openForm(tester);
      expect(find.text('Randevu iste'), findsOneWidget, reason: 'saat yok');
      await tap(tester, find.text('10.00'));
      expect(find.text('${Formatters.longDate(ten)}, 10.00'), findsOneWidget);
      await tap(tester, find.text('Randevu iste').last);

      verify(
        () => harness.appointments.request(
          id: 'r9',
          property: any(named: 'property'),
          customer: any(named: 'customer'),
          startAt: ten,
        ),
      ).called(1);
      final notification = sent();
      expect(notification.type, NotificationType.appointmentRequested);
      expect(notification.recipientId, 'u1');
      expect(find.text('Randevu'), findsOneWidget);
      verify(() => harness.appointments.read('r9')).called(1);
    });

    testWidgets('dolu saat seçilemez', (tester) async {
      when(() => harness.appointments.takenTimes(any(), any()))
          .thenAnswer((_) async => {ten});
      await openForm(tester);
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '10.00'),
      );
      expect(chip.onSelected, isNull);
    });

    testWidgets('gönderilemezse seçim kalır', (tester) async {
      whenRequested().thenAnswer(
        (_) async => throw AppException(AppErrorKind.network),
      );
      await openForm(tester);
      await tap(tester, find.text('10.00'));
      await tap(tester, find.text('Randevu iste').last);
      expect(
        find.text(AppException(AppErrorKind.network).message),
        findsOneWidget,
      );
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '10.00'))
            .selected,
        isTrue,
      );
      verifyNever(() => harness.notifications.send(any()));
    });

    for (final (role, status) in [
      (UserRole.agent, PropertyStatus.published),
      (UserRole.propertyOwner, PropertyStatus.published),
      (UserRole.customer, PropertyStatus.sold),
    ]) {
      testWidgets('${role.label}, ${status.label}: düğme yok', (tester) async {
        when(() => harness.properties.read(any()))
            .thenAnswer((_) async => propertyOf('10000001', status: status));
        await open(tester, AppRoutes.propertyPath('10000001'), role: role);
        expect(find.text('Randevu iste'), findsNothing);
      });
    }
  });

  group('TS-69: role ve duruma göre düğmeler', () {
    const all = ['Reddet', 'Onayla', 'İptal et', 'Tamamlandı yap'];
    List<String> buttons() => [
      for (final label in all)
        if (find.text(label).evaluate().isNotEmpty) label,
    ];

    Future<void> openDetail(
      WidgetTester tester,
      UserRole role,
      Appointment appointment,
    ) async {
      when(() => harness.appointments.read('r1'))
          .thenAnswer((_) async => appointment);
      await open(tester, AppRoutes.appointmentPath('r1'), role: role);
    }

    const pending = AppointmentStatus.pending;
    const approved = AppointmentStatus.approved;
    for (final (role, status, days, expected) in [
      (UserRole.agent, pending, 3, ['Reddet', 'Onayla']),
      (UserRole.agent, pending, -1, ['Reddet']),
      (UserRole.agent, approved, 3, ['İptal et']),
      (UserRole.agent, approved, -1, ['Tamamlandı yap']),
      (UserRole.agent, AppointmentStatus.completed, -1, <String>[]),
      (UserRole.customer, pending, 3, ['İptal et']),
      (UserRole.customer, approved, 3, ['İptal et']),
      (UserRole.customer, approved, -1, <String>[]),
      (UserRole.customer, AppointmentStatus.rejected, 3, <String>[]),
      (UserRole.officeOwner, pending, 3, <String>[]),
      (UserRole.propertyOwner, pending, 3, <String>[]),
    ]) {
      testWidgets('${role.label}, ${status.label}, $days gün: $expected', (
        tester,
      ) async {
        await openDetail(
          tester,
          role,
          appointmentOf(
            'r1',
            status: status,
            days: days,
            agentId: role == UserRole.agent ? 'u1' : 'a1',
            customerId: role == UserRole.customer ? 'u1' : 'm1',
          ),
        );
        expect(buttons(), expected);
      });
    }

    testWidgets('mal sahibi müşterinin bilgisini görmez', (tester) async {
      await openDetail(
        tester,
        UserRole.propertyOwner,
        appointmentOf('r1', agentId: 'a1'),
      );
      expect(find.text('Merkezde 3+1 daire'), findsOneWidget);
      expect(find.text('Can Er'), findsNothing);
      verifyNever(() => harness.appointments.readContact(any()));
    });

    testWidgets('danışman müşteriyi görür ve onaylar', (tester) async {
      when(() => harness.appointments.approve(any())).thenAnswer((_) async {});
      await openDetail(tester, UserRole.agent, appointmentOf('r1'));
      await tap(tester, find.text('Onayla'));
      await tap(tester, find.text('Onayla').last);
      verify(() => harness.appointments.approve(any())).called(1);
      expect(find.text('Randevu onaylandı.'), findsOneWidget);
      final notification = sent();
      expect(notification.type, NotificationType.appointmentApproved);
      expect(notification.recipientId, 'm1');
      await tester.scrollUntilVisible(
        find.text('Can Er'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
    });

    testWidgets('AC-06: saat doluysa neden gösterilir', (tester) async {
      when(() => harness.appointments.approve(any())).thenAnswer(
        (_) async => throw AppException.rule('Başka bir randevu var.'),
      );
      await openDetail(tester, UserRole.agent, appointmentOf('r1'));
      await tap(tester, find.text('Onayla'));
      await tap(tester, find.text('Onayla').last);
      expect(find.text('Başka bir randevu var.'), findsOneWidget);
      verifyNever(() => harness.notifications.send(any()));
    });

    testWidgets('müşteri gerekçeyle iptal eder', (tester) async {
      when(() => harness.appointments.cancel(any(), any(), any()))
          .thenAnswer((_) async {});
      await openDetail(
        tester,
        UserRole.customer,
        appointmentOf('r1', agentId: 'a1', customerId: 'u1'),
      );
      await tap(tester, find.text('İptal et'));
      await tester.enterText(find.byType(TextFormField), 'Gelemiyorum');
      await tap(tester, find.text('Randevuyu iptal et').last);
      verify(() => harness.appointments.cancel(any(), 'Gelemiyorum', any()))
          .called(1);
      expect(sent().recipientId, 'a1');
    });
  });

  group('SCR-11: liste', () {
    testWidgets('sekmeler ayrı okunur, satır ayrıntıyı açar', (tester) async {
      when(
        () => harness.appointments.upcoming(any(), after: any(named: 'after')),
      ).thenAnswer((_) async => ResultPage([appointmentOf('r1')]));
      await pumpSignedIn(tester, harness, role: UserRole.customer);
      await tester.tap(find.text('Randevu'));
      await tester.pumpAndSettle();
      expect(find.text('Beklemede'), findsOneWidget);

      await tap(tester, find.text('Geçmiş'));
      expect(find.text('Geçmiş randevu yok.'), findsOneWidget);
      await tap(tester, find.text('Yaklaşan'));
      await tap(tester, find.text('Beklemede'));
      expect(find.text('Randevu'), findsWidgets);
      expect(find.text('Ali Demir'), findsOneWidget);
    });

    testWidgets('K54: yanıtlanmayan talep', (tester) async {
      when(() => harness.appointments.past(any(), after: any(named: 'after')))
          .thenAnswer((_) async => ResultPage([appointmentOf('r1', days: -1)]));
      await pumpSignedIn(tester, harness, role: UserRole.customer);
      await tester.tap(find.text('Randevu'));
      await tester.pumpAndSettle();
      expect(find.text('Yaklaşan randevunuz yok.'), findsOneWidget);
      await tap(tester, find.text('Geçmiş'));
      expect(find.text('Yanıtlanmadı'), findsOneWidget);
    });
  });
}
