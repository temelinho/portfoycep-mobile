import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/utils/appointment_times.dart';
import 'package:portfoycep/models/app_notification.dart';
import 'package:portfoycep/models/appointment.dart';
import 'package:portfoycep/models/record_scope.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/appointment_repository.dart';
import 'package:portfoycep/repositories/notification_repository.dart';

import '../support/sample_data.dart';
import '../support/session_harness.dart';

/// TS-67: The documents that each appointment operation writes.
void main() {
  final customer = userOf(ayse);
  final agent = userOf(ayse, role: UserRole.agent, officeId: 'o1');
  final mine = RecordScope.of(customer);
  late FakeFirebaseFirestore firestore;
  late AppointmentRepository appointments;
  setUpAll(() => initializeDateFormatting('tr_TR'));
  setUp(() {
    firestore = FakeFirebaseFirestore();
    appointments = AppointmentRepository(firestore);
  });

  DateTime inDays(int days) {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day + days, 11);
  }

  Future<Appointment> request(String id, DateTime startAt) async {
    await appointments.request(
      id: id,
      property: propertyOf('10000001'),
      customer: customer,
      startAt: startAt,
    );
    return appointments.read(id);
  }

  Future<List<String>> slots() async => [
    for (final document
        in (await firestore.collection('appointment_slots').get()).docs)
      document.id,
  ];

  String slot(String agentId, DateTime startAt) =>
      '${agentId}_${AppointmentTimes.hourOf(startAt)}';

  Matcher throwsText(String text) => throwsA(
    isA<AppException>().having((e) => e.message, 'message', contains(text)),
  );

  test('talep ilanın bilgilerini ve iletişimi yazar', () async {
    final found = await request('r1', inDays(3));
    expect(found.propertyTitle, 'Merkezde 3+1 daire');
    expect(found.status, AppointmentStatus.pending);
    expect(found.startAt.toUtc(), inDays(3));
    expect((await appointments.readContact('r1')).name, customer.fullName);
    expect(await slots(), isEmpty);
  });

  test('AC-06: aynı saate ikinci onay verilmez', () async {
    final first = await request('r1', inDays(3));
    final second = await request('r2', inDays(3));
    await appointments.approve(first);
    await pumpEventQueue();
    expect(await slots(), [slot('u1', inDays(3))]);
    await expectLater(
      appointments.approve(second),
      throwsText('onaylı başka bir randevu var'),
    );
    expect(await appointments.takenTimes('u1', DateTime.now()), {inDays(3)});
  });

  test('onaylı randevu iptal edilince saat açılır', () async {
    await appointments.approve(await request('r1', inDays(3)));
    await pumpEventQueue();
    await appointments.cancel(
      await appointments.read('r1'),
      'Gelemiyorum',
      customer,
    );
    await pumpEventQueue();
    final found = await appointments.read('r1');
    expect(found.status, AppointmentStatus.cancelled);
    expect(found.reasonText, 'Gelemiyorum');
    expect(await slots(), isEmpty);
  });

  test('reddedilen talep onaylanamaz', () async {
    final found = await request('r1', inDays(3));
    await appointments.reject(found, 'Uygun değil', agent);
    await pumpEventQueue();
    await expectLater(
      appointments.approve(found),
      throwsText('bu sırada değişti'),
    );
  });

  test('tamamlanınca not yazılır', () async {
    await request('r1', inDays(-3));
    await firestore.doc('appointments/r1').update({'status': 'approved'});
    await appointments.complete(await appointments.read('r1'), 'Beğendi');
    await pumpEventQueue();
    expect((await appointments.read('r1')).status, AppointmentStatus.completed);
    expect(await appointments.readNote('r1'), 'Beğendi');
  });

  test('K53: yaklaşan ve geçmiş ayrılır', () async {
    await request('uzak', inDays(5));
    await request('yakin', inDays(2));
    await request('eski', inDays(-2));
    await appointments.reject(
      await request('ret', inDays(4)),
      'Uygun değil',
      agent,
    );
    await pumpEventQueue();
    expect(
      [for (final a in (await appointments.upcoming(mine)).items) a.id],
      ['yakin', 'uzak'],
    );
    expect(
      [for (final a in (await appointments.past(mine)).items) a.id],
      ['ret', 'eski'],
    );
  });

  test('mal sahibinin kayıtları birlikte sıralanır', () async {
    for (final (id, owner, days) in [
      ('a', 'w1', 4),
      ('b', 'w2', 2),
      ('c', 'w3', 3),
    ]) {
      await appointments.request(
        id: id,
        property: propertyOf('1', content: contentOf(ownerId: owner)),
        customer: customer,
        startAt: inDays(days),
      );
    }
    final scope = RecordScope.of(
      userOf(ayse, role: UserRole.propertyOwner, ownerIds: ['w1', 'w2']),
    );
    expect(
      [for (final a in (await appointments.upcoming(scope)).items) a.id],
      ['b', 'a'],
    );
  });

  test('BR-15: devirde kilit taşınır, çakışma devri durdurur', () async {
    await appointments.approve(await request('r1', inDays(3)));
    await pumpEventQueue();
    final open = await appointments.openOf(
      propertyOf('10000001'),
      RecordScope.of(agent),
    );
    expect(open.single.id, 'r1');
    await appointments.ensureFree('a2', open);
    await appointments.moveTo(open.single, 'a2');
    await pumpEventQueue();
    expect((await appointments.read('r1')).agentId, 'a2');
    expect(await slots(), [slot('a2', inDays(3))]);
    await expectLater(
      appointments.ensureFree('a2', open),
      throwsText('İlan devredilmedi'),
    );
  });

  test('bildirim bir kez yazılır, okunur ve silinir', () async {
    final notifications = NotificationRepository(firestore);
    final counts = <int>[];
    final subscription = notifications
        .unreadCount(['u1', 'w1'])
        .listen(counts.add);
    NewNotification to(String recipient) => NewNotification(
      type: NotificationType.appointmentRequested,
      sourceId: 'r1',
      recipientId: recipient,
      actorId: 'u2',
      subject: 'Merkezde 3+1 daire',
      startAt: inDays(3),
    );
    await notifications.send(to('u1'));
    await notifications.send(to('u1'));
    await notifications.send(to('w1'));
    await notifications.send(to('baska'));
    await pumpEventQueue();
    expect(counts.last, 2);

    final found = (await notifications.list(['u1'])).items.single;
    expect(found.id, 'r1_appointment_requested_u1');
    expect(found.startAt?.toUtc(), inDays(3));
    await notifications.markRead(found.id);
    await pumpEventQueue();
    expect(counts.last, 1);
    await notifications.markAllRead(['u1', 'w1']);
    await pumpEventQueue();
    expect(counts.last, 0);
    await notifications.delete(found.id);
    expect((await notifications.list(['u1'])).items, isEmpty);
    await subscription.cancel();
  });
}
