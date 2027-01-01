import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/models/portfolio_scope.dart';
import 'package:portfoycep/models/report.dart';
import 'package:portfoycep/repositories/report_repository.dart';

/// TS-89
void main() {
  test('K68: dönemler Türkiye saatine göre ayın ilk günü başlar', () {
    // 1 January 2027, 00.30 in Turkey.
    final now = DateTime.utc(2026, 12, 31, 21, 30);
    DateTime start(ReportPeriod period) => period.startAt(now);
    expect(start(ReportPeriod.month), DateTime.utc(2026, 12, 31, 21));
    expect(start(ReportPeriod.quarter), DateTime.utc(2026, 10, 31, 21));
    expect(start(ReportPeriod.year), DateTime.utc(2026, 12, 31, 21));
  });

  test('yalnızca kapsamdaki ve dönemdeki kayıtlar sayılır', () async {
    final firestore = FakeFirebaseFirestore();
    final from = DateTime.utc(2026, 12);
    final inside = Timestamp.fromDate(DateTime.utc(2026, 12, 15));
    final before = Timestamp.fromDate(DateTime.utc(2026, 11, 15));
    Future<void> add(String collection, Map<String, Object?> data) => firestore
        .collection(collection)
        .add({'officeId': 'o1', 'agentId': 'a1', ...data});

    for (final startAt in [inside, before]) {
      await add('appointments', {'status': 'completed', 'startAt': startAt});
      await add('offers', {'createdAt': startAt});
      await add('properties', {'status': 'sold', 'closedAt': startAt});
    }
    await add('appointments', {'status': 'approved', 'startAt': inside});
    await add('properties', {'status': 'published', 'closedAt': null});
    await add('offers', {'createdAt': inside, 'agentId': 'a2'});
    await add('offers', {'createdAt': inside, 'officeId': 'o2'});

    final reports = ReportRepository(firestore);
    final own = await reports.numbers(
      const PortfolioScope(officeId: 'o1', agentId: 'a1'),
      from,
    );
    expect((own.appointments, own.offers, own.closed), (1, 1, 1));
    final office = await reports.numbers(
      const PortfolioScope(officeId: 'o1'),
      from,
    );
    expect(office.offers, 2);
  });
}
