import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/error_mapper.dart';
import '../models/activity_log.dart';
import '../models/appointment.dart';
import '../models/portfolio_scope.dart';
import '../models/report.dart';
import 'scoped_query.dart';

/// Numbers that the server counts, without reading the records (AR-18).
class ReportRepository {
  ReportRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Future<PeriodNumbers> numbers(PortfolioScope scope, DateTime from) =>
      guard(() async {
        final start = Timestamp.fromDate(from);
        Query<Map<String, dynamic>> of(String collection) =>
            _firestore.collection(collection).scopedTo(scope);
        final [appointments, offers, closed] = await Future.wait([
          for (final query in [
            of(Collections.appointments)
                .where('status', isEqualTo: AppointmentStatus.completed.id)
                .where('startAt', isGreaterThanOrEqualTo: start),
            of(Collections.offers)
                .where('createdAt', isGreaterThanOrEqualTo: start),
            // Empty while a property is open.
            of(Collections.properties)
                .where('closedAt', isGreaterThanOrEqualTo: start),
          ])
            query.count().get(),
        ]);
        return PeriodNumbers(
          appointments: appointments.count ?? 0,
          offers: offers.count ?? 0,
          closed: closed.count ?? 0,
        );
      });

  /// FR-RPT-05: Latest first.
  Future<List<ActivityLog>> lastLogs(String officeId) => guard(() async {
    final found = await _firestore
        .collection(Collections.activityLogs)
        .where('officeId', isEqualTo: officeId)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();
    return [
      for (final document in found.docs)
        ActivityLog.fromMap(document.id, document.data()),
    ];
  });
}
