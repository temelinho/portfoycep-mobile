import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/app_notification.dart';
import 'package:portfoycep/models/customer_request.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/property_filter.dart';
import 'package:portfoycep/models/user_role.dart';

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
    UserRole role = UserRole.customer,
  }) async {
    final router = await pumpSignedIn(
      tester,
      harness,
      role: role,
      officeId: role == UserRole.customer ? null : 'o1',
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

  group('TS-86: talep formu ve Taleplerim', () {
    testWidgets('zorunlu alanlar istenir, talep kaydedilir', (tester) async {
      await open(tester, AppRoutes.newRequest);
      await tap(tester, find.text('Kaydet'));
      expect(find.text('İl seçin.'), findsOneWidget);
      verifyNever(() => harness.requests.add(any(), any()));

      await tap(tester, find.byKey(const ValueKey('city')));
      await tap(tester, find.text('Malatya').last);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'En yüksek fiyat'),
        '5000000',
      );
      await tap(tester, find.text('Kaydet'));
      final content =
          verify(() => harness.requests.add('u1', captureAny())).captured.single
              as RequestContent;
      expect(content.cityName, 'Malatya');
      expect(content.districtId, isNull);
      expect(content.minPrice, 0);
      expect(content.maxPrice, 5000000);
    });

    testWidgets('BR-16: yer yoksa mesaj formda kalır', (tester) async {
      when(() => harness.requests.read('u1_1'))
          .thenAnswer((_) async => requestOf('u1_1'));
      when(() => harness.requests.update(any(), any()))
          .thenThrow(AppException.rule('En fazla 5 talebiniz olabilir.'));
      await open(tester, AppRoutes.editRequestPath('u1_1'));
      expect(find.text('5.000.000'), findsOneWidget);
      await tap(tester, find.text('Kaydet'));
      expect(find.text('En fazla 5 talebiniz olabilir.'), findsOneWidget);
    });

    testWidgets('duraklatılır, kapatılır; beş taleple ekleme kapanır', (
      tester,
    ) async {
      when(() => harness.requests.mine('u1')).thenAnswer(
        (_) async => [for (var i = 1; i <= 5; i++) requestOf('u1_$i')],
      );
      await open(tester, AppRoutes.requests);
      expect(find.text('Ekle'), findsNothing);
      await tap(tester, find.byTooltip('Talep işlemleri').first);
      await tap(tester, find.text('Duraklat'));
      verify(() => harness.requests.changeStatus('u1_1', RequestStatus.paused))
          .called(1);
      await tap(tester, find.byTooltip('Talep işlemleri').first);
      await tap(tester, find.text('Kapat'));
      await tap(tester, find.widgetWithText(FilledButton, 'Kapat'));
      verify(() => harness.requests.changeStatus('u1_1', RequestStatus.closed))
          .called(1);
    });
  });

  group('TS-87: eşleşme', () {
    testWidgets('talebe uyan ilanlar listelenir', (tester) async {
      when(() => harness.properties.search(any(), after: any(named: 'after')))
          .thenAnswer((_) async => ResultPage([propertyOf(propertyId)]));
      await open(tester, AppRoutes.requestMatchesPath('u1_1'));
      expect(find.text('Merkezde 3+1 daire'), findsOneWidget);
      final filter =
          verify(
                () => harness.properties.search(
                  captureAny(),
                  after: any(named: 'after'),
                ),
              ).captured.last
              as PropertyFilter;
      expect(filter.cityId, '44');
      expect(filter.minBedrooms, 3);
    });

    testWidgets('FR-REQ-04: danışman ölçütleri görür, kişiyi görmez', (
      tester,
    ) async {
      when(() => harness.requests.matching(any()))
          .thenAnswer((_) async => [requestOf('m1_1')]);
      await open(
        tester,
        AppRoutes.propertyRequestsPath(propertyId),
        role: UserRole.agent,
      );
      expect(find.text('Satılık daire'), findsOneWidget);
      expect(find.text('3.000.000 – 5.000.000 TL'), findsOneWidget);
      expect(find.textContaining('05'), findsNothing);
    });

    testWidgets('AC-10: yayına alınınca her müşteriye bir bildirim gider', (
      tester,
    ) async {
      when(() => harness.properties.read(any())).thenAnswer(
        (_) async => propertyOf(
          propertyId,
          agentId: 'u1',
          status: PropertyStatus.passive,
        ),
      );
      when(() => harness.requests.matching(any())).thenAnswer(
        (_) async => [requestOf('m1_2'), requestOf('m2_1'), requestOf('m1_1')],
      );
      await open(
        tester,
        AppRoutes.propertyPath(propertyId),
        role: UserRole.agent,
      );
      await tap(tester, find.text('Yayına al'));
      final sent = verify(() => harness.notifications.send(captureAny()))
          .captured
          .cast<NewNotification>();
      expect(
        {for (final n in sent) n.id},
        {
          '${propertyId}_request_matched1_m1',
          '${propertyId}_request_matched1_m2',
        },
      );
    });

    testWidgets('eşleşme okunamazsa ilan yine yayına alınır', (tester) async {
      when(() => harness.properties.read(any())).thenAnswer(
        (_) async => propertyOf(
          propertyId,
          agentId: 'u1',
          status: PropertyStatus.passive,
        ),
      );
      when(() => harness.requests.matching(any()))
          .thenThrow(AppException(AppErrorKind.network));
      await open(
        tester,
        AppRoutes.propertyPath(propertyId),
        role: UserRole.agent,
      );
      await tap(tester, find.text('Yayına al'));
      expect(find.text('İlan yayına alındı.'), findsOneWidget);
    });
  });
}
