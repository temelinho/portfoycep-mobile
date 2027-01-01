import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/app_notification.dart';
import 'package:portfoycep/models/appointment.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/providers/open_deals_checker.dart';
import 'package:portfoycep/providers/property_deals.dart';
import 'package:portfoycep/core/state/result_page.dart';

import '../support/sample_data.dart';
import '../support/session_harness.dart';

/// K52: The appointments follow the property.
void main() {
  final owner = userOf(ayse, role: UserRole.officeOwner, officeId: 'o1');
  final agent = userOf(ayse, role: UserRole.agent, officeId: 'o1');
  late SessionHarness harness;
  late PropertyDeals deals;
  setUp(() {
    harness = SessionHarness();
    deals = PropertyDeals(
      appointments: harness.appointments,
      offers: harness.offers,
      notifications: harness.notifications,
    );
    when(() => harness.appointments.openOf(any(), any()))
        .thenAnswer((_) async => [appointmentOf('r1'), appointmentOf('r2')]);
    when(() => harness.appointments.cancel(any(), any(), any()))
        .thenAnswer((_) async {});
    when(() => harness.appointments.moveTo(any(), any()))
        .thenAnswer((_) async {});
  });

  test(
    'BR-13: ilan satılınca randevular kapanır, müşteriye bildirilir',
    () async {
      await deals.settle(
        propertyOf('10000001', status: PropertyStatus.sold),
        agent,
      );
      verify(
        () => harness.appointments.cancel(
          any(),
          Appointment.propertyClosed,
          agent,
        ),
      ).called(2);
      final sent = verify(() => harness.notifications.send(captureAny()))
          .captured
          .cast<NewNotification>();
      expect([for (final n in sent) n.recipientId], ['m1', 'm1']);
    },
  );

  test('BR-15: devirden sonra randevular yeni emlakçıya geçer', () async {
    final property = propertyOf('10000001');
    await deals.settle(property, owner);
    verify(() => harness.appointments.moveTo(any(), property.agentId))
        .called(2);
    verifyNever(() => harness.appointments.cancel(any(), any(), any()));
  });

  test('açık ilanda emlakçının yapacağı iş yoktur', () async {
    await deals.settle(propertyOf('10000001'), agent);
    verifyNever(() => harness.appointments.openOf(any(), any()));
  });

  test('yarıda kalan iş ilanın kaydını bozmaz', () async {
    when(() => harness.appointments.cancel(any(), any(), any()))
        .thenAnswer((_) async => throw AppException(AppErrorKind.network));
    await deals.settle(
      propertyOf('10000001', status: PropertyStatus.sold),
      agent,
    );
    verifyNever(() => harness.notifications.send(any()));
  });

  test('BR-18: açık işlemi olan müşteri ofis kuramaz', () async {
    final checker = OpenDealsChecker(
      appointments: harness.appointments,
      offers: harness.offers,
      requests: harness.requests,
    );
    await checker.ensureNone('u1');
    when(() => harness.offers.list(any(), isOpen: true))
        .thenAnswer((_) async => ResultPage([offerOf()]));
    when(() => harness.appointments.upcoming(any()))
        .thenAnswer((_) async => ResultPage([appointmentOf('r1')]));
    when(() => harness.requests.mine('u1'))
        .thenAnswer((_) async => [requestOf('u1_1')]);
    await expectLater(
      checker.ensureNone('u1'),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          contains('1 yaklaşan randevu, 1 açık teklif, 1 açık talep'),
        ),
      ),
    );
  });
}
