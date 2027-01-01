import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/activity_log.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/user_role.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

/// TS-55: SCR-07, its buttons and the rows that only managers see.
void main() {
  const id = '10000001';
  late SessionHarness harness;
  setUp(() => harness = SessionHarness());

  Future<void> open(
    WidgetTester tester, {
    UserRole role = UserRole.agent,
    required Property property,
  }) async {
    when(() => harness.properties.read(id)).thenAnswer((_) async => property);
    final router = await pumpSignedIn(
      tester,
      harness,
      role: role,
      officeId: role == UserRole.agent || role == UserRole.officeOwner
          ? 'o1'
          : null,
    );
    router.push(AppRoutes.propertyPath(id)).ignore();
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).last,
      );

  List<String> barButtons(WidgetTester tester) => [
    for (final label in const [
      'Düzenle',
      'Yayına al',
      'Satıldı yap',
      'Kiralandı yap',
      'Yeniden yayına al',
    ])
      if (find.text(label).evaluate().isNotEmpty) label,
  ];

  void verifyStatus(PropertyStatus status, {String? note}) => verify(
    () => harness.properties.changeStatus(
      any(),
      status,
      actor: any(named: 'actor'),
      note: note,
    ),
  ).called(1);

  final rental = contentOf(transactionType: TransactionType.forRent);
  for (final (property, buttons) in [
    (propertyOf(id, status: PropertyStatus.draft), ['Düzenle', 'Yayına al']),
    (propertyOf(id), ['Düzenle', 'Satıldı yap']),
    (propertyOf(id, content: rental), ['Düzenle', 'Kiralandı yap']),
    (propertyOf(id, status: PropertyStatus.passive), ['Düzenle', 'Yayına al']),
    (propertyOf(id, status: PropertyStatus.sold), ['Yeniden yayına al']),
  ]) {
    for (final type in [AccountType.customer, AccountType.agent]) {
      final isCustomer = type == AccountType.customer;
      testWidgets('TS-93: ofisi olmayan ${type.label} hesabının düğmeleri', (
        tester,
      ) async {
        when(() => harness.properties.read(id))
            .thenAnswer((_) async => propertyOf(id));
        final router = await pumpSignedIn(tester, harness, accountType: type);
        router.push(AppRoutes.propertyPath(id)).ignore();
        await tester.pumpAndSettle();

        final shown = isCustomer ? findsOneWidget : findsNothing;
        expect(find.text(propertyOf(id).content.title), findsWidgets);
        expect(find.text('Teklif ver'), shown);
        expect(find.text('Randevu iste'), shown);
        expect(find.byTooltip('Favorilere ekle'), shown);
        if (!isCustomer) verifyNever(() => harness.offers.find(any(), any()));
      });
    }

    testWidgets('${property.content.transactionType.label}, '
        '${property.status.label}: $buttons', (tester) async {
      await open(tester, property: property);
      expect(barButtons(tester), buttons);
    });
  }

  for (final role in [UserRole.customer, UserRole.propertyOwner]) {
    testWidgets('${role.label} işlem düğmesi ve adres görmez', (tester) async {
      await open(tester, role: role, property: propertyOf(id));
      expect(find.text('4.250.000 TL'), findsOneWidget);
      expect(barButtons(tester), isEmpty);
      expect(find.byTooltip('İlan işlemleri'), findsNothing);
      await show(tester, find.text('Ali Demir'));
      expect(find.text('Açık adres'), findsNothing);
      verifyNever(() => harness.properties.readDetails(any()));
    });
  }

  testWidgets('başka emlakçının ilanı yalnızca görüntülenir', (tester) async {
    await open(tester, property: propertyOf(id, agentId: 'a2'));
    expect(barButtons(tester), isEmpty);
    verifyNever(() => harness.properties.readDetails(any()));
  });

  testWidgets('emlakçı adresi görür, devir düğmesi yoktur', (tester) async {
    await open(tester, property: propertyOf(id));
    await show(tester, find.text('Niyazi Mahallesi No: 5'));
    expect(find.text('Hasan Kaya'), findsOneWidget);
    await tester.tap(find.byTooltip('İlan işlemleri'));
    await tester.pumpAndSettle();
    expect(find.text('Pasife al'), findsOneWidget);
    expect(find.text('Emlakçıya devret'), findsNothing);
    expect(find.text('Taslağı sil'), findsNothing);
  });

  testWidgets('onaydan sonra satıldı yapılır', (tester) async {
    await open(tester, property: propertyOf(id));
    await tap(tester, find.text('Satıldı yap'));
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    verifyNever(
      () => harness.properties.changeStatus(
        any(),
        any(),
        actor: any(named: 'actor'),
        note: any(named: 'note'),
      ),
    );
    await tap(tester, find.text('Satıldı yap'));
    await tester.tap(find.widgetWithText(FilledButton, 'Satıldı yap').last);
    await tester.pumpAndSettle();
    verifyStatus(PropertyStatus.sold);
    expect(find.text('İlan satıldı olarak işaretlendi.'), findsOneWidget);
  });

  testWidgets('yeniden yayına almak için gerekçe zorunludur', (tester) async {
    await open(tester, property: propertyOf(id, status: PropertyStatus.sold));
    await tap(tester, find.text('Yeniden yayına al'));
    final confirm = find.widgetWithText(FilledButton, 'Yayına al');
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('Gerekçe en az 5 karakter olmalı.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Alıcı vazgeçti');
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    verifyStatus(PropertyStatus.published, note: 'Alıcı vazgeçti');
  });

  testWidgets('sunucu reddederse mesajı gösterilir', (tester) async {
    await open(tester, property: propertyOf(id, status: PropertyStatus.draft));
    when(
      () => harness.properties.changeStatus(
        any(),
        any(),
        actor: any(named: 'actor'),
        note: any(named: 'note'),
      ),
    ).thenThrow(AppException.rule('En az bir fotoğraf ekleyin.'));
    await tap(tester, find.text('Yayına al'));
    expect(find.text('En az bir fotoğraf ekleyin.'), findsOneWidget);
  });

  testWidgets('FR-PRP-09: ofis yöneticisi devreder, geçmişi görür', (
    tester,
  ) async {
    when(() => harness.agents.active('o1', after: any(named: 'after')))
        .thenAnswer(
          (_) async =>
              ResultPage([agentOf('u1'), agentOf('a2', fullName: 'Veli Kaya')]),
        );
    when(() => harness.properties.history(any())).thenAnswer(
      (_) async => [
        ActivityLog(
          propertyId: '10000001',
          actorName: 'Ali Demir',
          change: LoggedChange.price,
          oldValue: 4500000,
          newValue: 4250000,
          createdAt: DateTime.utc(2026, 12, 22, 11),
        ),
      ],
    );
    when(
      () =>
          harness.properties.transfer(any(), any(), actor: any(named: 'actor')),
    ).thenAnswer((_) async {});
    await open(tester, role: UserRole.officeOwner, property: propertyOf(id));
    await show(tester, find.text('Fiyat: 4.500.000 TL → 4.250.000 TL'));
    expect(find.text('Ali Demir · 22 Ara 14.00'), findsOneWidget);

    await tester.tap(find.byTooltip('İlan işlemleri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emlakçıya devret'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Veli Kaya'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Devret'));
    await tester.pumpAndSettle();
    verify(
      () => harness.properties.transfer(
        any(),
        any(that: isA<Object>().having((a) => '$a', 'agent', isNotEmpty)),
        actor: any(named: 'actor'),
      ),
    ).called(1);
  });

  testWidgets('taslak silinince sayfa kapanır', (tester) async {
    when(() => harness.properties.deleteDraft(any())).thenAnswer((_) async {});
    await open(tester, property: propertyOf(id, status: PropertyStatus.draft));
    await tester.tap(find.byTooltip('İlan işlemleri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Taslağı sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    expect(find.text('Taslak silindi.'), findsOneWidget);
  });

  testWidgets('yayından kalkmış ilan açıklanır', (tester) async {
    when(() => harness.properties.read(id))
        .thenThrow(AppException(AppErrorKind.permissionDenied));
    final router = await pumpSignedIn(tester, harness);
    router.push(AppRoutes.propertyPath(id)).ignore();
    await tester.pumpAndSettle();
    expect(find.text('Bu ilan yayında değil veya bulunamadı.'), findsOneWidget);
  });
}
