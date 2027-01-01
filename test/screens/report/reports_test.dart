import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/activity_log.dart';
import 'package:portfoycep/models/portfolio_scope.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/report.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/screens/report/property_chart.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

/// TS-90
void main() {
  const office = PortfolioScope(officeId: 'o1');
  late SessionHarness harness;
  setUp(() {
    harness = SessionHarness();
    when(() => harness.properties.count(any(), PropertyStatus.published))
        .thenAnswer((_) async => 7);
    when(() => harness.properties.count(any(), PropertyStatus.sold))
        .thenAnswer((_) async => 3);
  });

  Future<void> open(WidgetTester tester, UserRole role) async {
    final router = await pumpSignedIn(
      tester,
      harness,
      role: role,
      officeId: 'o1',
    );
    router.push(AppRoutes.reports).ignore();
    await tester.pumpAndSettle();
  }

  testWidgets('ofis yöneticisi danışmanları ve son işlemleri görür', (
    tester,
  ) async {
    when(() => harness.agents.active('o1', after: any(named: 'after')))
        .thenAnswer((_) async => ResultPage([agentOf('a1')]));
    when(
      () => harness.reports.numbers(
        const PortfolioScope(officeId: 'o1', agentId: 'a1'),
        any(),
      ),
    ).thenAnswer(
      (_) async =>
          const PeriodNumbers(appointments: 41, offers: 42, closed: 43),
    );
    when(() => harness.reports.lastLogs('o1')).thenAnswer(
      (_) async => [
        ActivityLog(
          propertyId: '10000009',
          actorName: 'Ali Demir',
          change: LoggedChange.status,
          oldValue: 'published',
          newValue: 'sold',
          createdAt: DateTime.utc(2026, 12, 22, 11),
        ),
      ],
    );
    await open(tester, UserRole.officeOwner);
    final chart = find.byType(PropertyChart);
    for (final label in ['Yayında', '7', 'Satıldı', '3']) {
      expect(
        find.descendant(of: chart, matching: find.text(label)),
        findsOneWidget,
      );
    }
    await tester.scrollUntilVisible(
      find.textContaining('İlan no 10000009'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    for (final number in ['41', '42', '43']) {
      expect(find.text(number, skipOffstage: false), findsOneWidget);
    }
  });

  testWidgets('danışman yalnızca kendi sayılarını görür', (tester) async {
    await open(tester, UserRole.agent);
    expect(find.text('Açık ilan (şu an)'), findsOneWidget);
    expect(find.text('Danışmanlar'), findsNothing);
    expect(find.text('Son işlemler'), findsNothing);
    verifyNever(() => harness.reports.lastLogs(any()));
    verifyNever(() => harness.reports.numbers(office, any()));
  });

  testWidgets('dönem değişince sayılar yeniden okunur', (tester) async {
    await open(tester, UserRole.officeOwner);
    await tester.tap(find.text('Son 3 ay'));
    await tester.pumpAndSettle();
    final starts = verify(() => harness.reports.numbers(office, captureAny()))
        .captured
        .cast<DateTime>();
    expect(starts, hasLength(2));
    expect(starts.last.isBefore(starts.first), isTrue);
  });

  testWidgets('hata gösterilir ve yeniden denenir', (tester) async {
    when(() => harness.reports.numbers(any(), any()))
        .thenThrow(AppException(AppErrorKind.network));
    await open(tester, UserRole.agent);
    expect(find.text('Tekrar dene'), findsOneWidget);
    when(() => harness.reports.numbers(any(), any())).thenAnswer(
      (_) async => const PeriodNumbers(appointments: 5, offers: 0, closed: 0),
    );
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('dar ekranda ve büyük yazıda taşmaz', (tester) async {
    tester.view.physicalSize = const Size(320, 640) * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, UserRole.officeOwner);
    expect(tester.takeException(), isNull);
  });
}
