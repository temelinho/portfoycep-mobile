import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../core/utils/appointment_times.dart';
import '../core/utils/formatters.dart';
import '../models/app_user.dart';
import '../models/customer.dart';
import '../models/appointment.dart';
import '../models/property.dart';
import '../models/record_scope.dart';
import 'guarded_transaction.dart';
import 'record_query.dart';

/// The `appointments` collection with the locks in `appointment_slots`.
class AppointmentRepository {
  AppointmentRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _appointments =>
      _firestore.collection(Collections.appointments);

  CollectionReference<Map<String, dynamic>> get _slots =>
      _firestore.collection(Collections.appointmentSlots);

  DocumentReference<Map<String, dynamic>> _private(String id, String name) =>
      _appointments
          .doc(id)
          .collection(Collections.appointmentPrivate)
          .doc(name);

  DocumentReference<Map<String, dynamic>> _slot(
    String agentId,
    DateTime startAt,
  ) => _slots.doc('${agentId}_${AppointmentTimes.hourOf(startAt)}');

  static final _openStatuses = [
    for (final status in AppointmentStatus.values)
      if (status.isOpen) status.id,
  ];

  /// Made before writing, so that trying again adds one record (AR-21).
  String newId() => _appointments.doc().id;

  /// K53: Open ones that did not start yet, the next one first.
  Future<ResultPage<Appointment>> upcoming(
    RecordScope scope, {
    Object? after,
  }) => _appointments.pageOf(
    scope,
    after: after,
    narrow: _openAfterNow,
    parse: Appointment.fromMap,
    compare: (a, b) => a.startAt.compareTo(b.startAt),
  );

  Query<Map<String, dynamic>> _openAfterNow(
    Query<Map<String, dynamic>> query,
  ) => query
      .where('status', whereIn: _openStatuses)
      .where('startAt', isGreaterThan: Timestamp.now())
      .orderBy('startAt');

  /// Everything else, the latest first.
  Future<ResultPage<Appointment>> past(RecordScope scope, {Object? after}) {
    final now = DateTime.now();
    return _appointments.pageOf(
      scope,
      after: after,
      narrow: (query) => query.orderBy('startAt', descending: true),
      parse: Appointment.fromMap,
      compare: (a, b) => b.startAt.compareTo(a.startAt),
      keep: (appointment) => !appointment.isUpcomingAt(now),
    );
  }

  /// FR-CRM-03: What a user of the app did with one agent, the latest first.
  Future<List<Appointment>> ofCustomer(Customer customer) => guard(() async {
    final found = await _appointments
        .where('officeId', isEqualTo: customer.officeId)
        .where('agentId', isEqualTo: customer.agentId)
        .where('customerId', isEqualTo: customer.userId)
        .limit(50)
        .get();
    return [
      for (final document in found.docs)
        Appointment.fromMap(document.id, document.data()),
    ]..sort((a, b) => b.startAt.compareTo(a.startAt));
  });

  Future<Appointment> read(String id) => guard(() async {
    final data = (await _appointments.doc(id).get()).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return Appointment.fromMap(id, data);
  });

  /// Not for the property owner (FR-APT-07).
  Future<CustomerContact> readContact(String id) => guard(() async {
    final data = (await _private(id, 'contact').get()).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return CustomerContact.fromMap(data);
  });

  /// The note of the agent after the visit, only for the office.
  Future<String?> readNote(String id) => guard(
    () async => (await _private(id, 'result').get()).data()?['note'] as String?,
  );

  /// Times of the agent that are already taken.
  Future<Set<DateTime>> takenTimes(String agentId, DateTime now) =>
      guard(() async {
        final found = await _slots
            .where('agentId', isEqualTo: agentId)
            .where('startAt', isGreaterThan: Timestamp.fromDate(now))
            .get();
        return {
          for (final document in found.docs)
            if (document.data()['startAt'] case final Timestamp time)
              time.toDate().toUtc(),
        };
      });

  /// FR-APT-01
  Future<void> request({
    required String id,
    required Property property,
    required AppUser customer,
    required DateTime startAt,
  }) => guard(() {
    final batch = _firestore.batch()
      ..set(_appointments.doc(id), {
        'propertyId': property.id,
        'propertyTitle': property.content.title,
        'officeId': property.officeId,
        'agentId': property.agentId,
        'ownerId': property.content.ownerId,
        'customerId': customer.id,
        'customerRecordId': null,
        'startAt': Timestamp.fromDate(startAt),
        'status': AppointmentStatus.pending.id,
        'closeReason': null,
        'closedBy': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      })
      ..set(
        _private(id, 'contact'),
        CustomerContact(name: customer.fullName, phone: customer.phone).toMap(),
      );
    return batch.commit();
  });

  /// BR-09: The lock has one possible id for each hour of the agent.
  Future<void> approve(Appointment appointment) => _change(
    appointment,
    to: AppointmentStatus.approved,
    from: {AppointmentStatus.pending},
    write: (transaction, current) async {
      final slot = _slot(current.agentId, current.startAt);
      if ((await transaction.get(slot)).exists) throw _busy(current.startAt);
      _take(transaction, current, current.agentId);
    },
  );

  Future<void> reject(Appointment appointment, String reason, AppUser actor) =>
      _change(
        appointment,
        to: AppointmentStatus.rejected,
        from: {AppointmentStatus.pending},
        reason: reason,
        actor: actor,
      );

  /// Also frees the time of the agent. Returns without a change when the
  /// appointment is already cancelled.
  Future<void> cancel(Appointment appointment, String reason, AppUser actor) =>
      _change(
        appointment,
        to: AppointmentStatus.cancelled,
        from: {AppointmentStatus.pending, AppointmentStatus.approved},
        reason: reason,
        actor: actor,
        write: (transaction, current) async {
          if (current.status == AppointmentStatus.approved) {
            transaction.delete(_slot(current.agentId, current.startAt));
          }
        },
      );

  Future<void> complete(Appointment appointment, String? note) => _change(
    appointment,
    to: AppointmentStatus.completed,
    from: {AppointmentStatus.approved},
    write: (transaction, current) async {
      if (note == null) return;
      transaction.set(_private(current.id, 'result'), {
        'note': note,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    },
  );

  Future<void> _change(
    Appointment appointment, {
    required AppointmentStatus to,
    required Set<AppointmentStatus> from,
    String? reason,
    AppUser? actor,
    Future<void> Function(Transaction transaction, Appointment current)? write,
  }) => _firestore.guardedTransaction((transaction) async {
    final current = await _read(transaction, appointment.id);
    if (current.status == to) return;
    if (!from.contains(current.status)) throw _changedMeanwhile();
    await write?.call(transaction, current);
    transaction.update(_appointments.doc(current.id), {
      'status': to.id,
      'closeReason': ?reason,
      'closedBy': ?actor?.id,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  /// Open appointments of a property that did not start yet.
  Future<List<Appointment>> openOf(Property property, RecordScope scope) =>
      guard(() async {
        final found = await _openAfterNow(
          _appointments
              .matching(scope.queries.single)
              .where('propertyId', isEqualTo: property.id),
        ).get();
        return [
          for (final document in found.docs)
            Appointment.fromMap(document.id, document.data()),
        ];
      });

  /// BR-15: Stops before a property is given to an agent who is busy at the
  /// time of one of [appointments].
  Future<void> ensureFree(
    String agentId,
    Iterable<Appointment> appointments,
  ) => guard(() async {
    for (final appointment in appointments) {
      if (appointment.status != AppointmentStatus.approved) continue;
      final slot = await _slot(agentId, appointment.startAt).get();
      if (slot.exists) {
        throw AppException.rule(
          'Seçilen emlakçının ${Formatters.shortDateTime(appointment.startAt)} '
          'saatinde başka bir randevusu var. İlan devredilmedi.',
        );
      }
    }
  });

  /// BR-15: Gives the appointment and its lock to the new agent.
  Future<void> moveTo(Appointment appointment, String agentId) =>
      _firestore.guardedTransaction((transaction) async {
        final current = await _read(transaction, appointment.id);
        if (current.agentId == agentId || !current.status.isOpen) return;
        if (current.status == AppointmentStatus.approved) {
          final slot = _slot(agentId, current.startAt);
          if ((await transaction.get(slot)).exists) {
            throw _busy(current.startAt);
          }
          transaction.delete(_slot(current.agentId, current.startAt));
          _take(transaction, current, agentId);
        }
        transaction.update(_appointments.doc(current.id), {
          'agentId': agentId,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

  void _take(
    Transaction transaction,
    Appointment appointment,
    String agentId,
  ) => transaction.set(_slot(agentId, appointment.startAt), {
    'agentId': agentId,
    'appointmentId': appointment.id,
    'startAt': Timestamp.fromDate(appointment.startAt),
  });

  Future<Appointment> _read(Transaction transaction, String id) async {
    final data = (await transaction.get(_appointments.doc(id))).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return Appointment.fromMap(id, data);
  }

  static AppException _busy(DateTime startAt) => AppException.rule(
    '${Formatters.shortDateTime(startAt)} saatinde onaylı başka bir randevu '
    'var.',
  );

  static AppException _changedMeanwhile() => AppException.rule(
    'Randevunun durumu bu sırada değişti. Sayfayı yenileyip tekrar deneyin.',
  );
}
