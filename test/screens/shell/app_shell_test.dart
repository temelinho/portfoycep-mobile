import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/user_repository.dart';
import 'package:portfoycep/widgets/number_card.dart';

import '../../support/app_tester.dart';
import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;

  setUp(() => harness = SessionHarness());

  Future<void> openHome(
    WidgetTester tester, {
    UserRole role = UserRole.officeOwner,
  }) => pumpSignedIn(
    tester,
    harness,
    role: role,
    officeId: role == UserRole.officeOwner || role == UserRole.agent
        ? 'o1'
        : null,
  );

  int? selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  List<String> tabs(WidgetTester tester) => [
    for (final tab in tester.widgetList<NavigationDestination>(
      find.byType(NavigationDestination),
    ))
      tab.label,
  ];

  for (final role in UserRole.values) {
    testWidgets('K42: ${role.label} menüsü Profil ile biter', (tester) async {
      await openHome(tester, role: role);
      expect(tabs(tester), [
        'Ana sayfa',
        if (role == UserRole.customer) ...['Ara', 'Favoriler'],
        if (role == UserRole.officeOwner || role == UserRole.agent) 'Portföy',
        if (role == UserRole.propertyOwner) 'Mülklerim',
        if (role == UserRole.officeOwner) 'Emlakçılar' else 'Randevu',
        if (role == UserRole.agent || role == UserRole.propertyOwner)
          'Teklifler',
        'Profil',
      ]);
    });
  }

  for (final type in [AccountType.agent, AccountType.officeOwner]) {
    testWidgets('TS-93: ofisi olmayan ${type.label} yalnızca ilanlara bakar', (
      tester,
    ) async {
      await pumpSignedIn(tester, harness, accountType: type);
      expect(tabs(tester), ['Ana sayfa', 'Ara', 'Profil']);
    });
  }

  testWidgets('rol değişince menü yeniden giriş yapmadan değişir (AR-13)', (
    tester,
  ) async {
    await openHome(tester, role: UserRole.customer);
    harness.emit(
      UserFound(userOf(ayse, role: UserRole.officeOwner, officeId: 'o1')),
    );
    await tester.pumpAndSettle();
    expect(tabs(tester), contains('Emlakçılar'));
  });

  testWidgets('ana sayfaya dönünce sayılar yenilenir', (tester) async {
    when(() => harness.agents.countActive('o1')).thenAnswer((_) async => 4);
    await openHome(tester);
    await tester.scrollUntilVisible(find.text('4'), 100);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.widgetWithText(NumberCard, 'Bekleyen davet'),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 2);

    when(() => harness.agents.countActive('o1')).thenAnswer((_) async => 3);
    await tester.tap(find.text('Ana sayfa'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 0);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('sayılar okunamazsa yeniden denenir', (tester) async {
    when(() => harness.agents.countActive('o1'))
        .thenAnswer((_) async => throw AppException(AppErrorKind.network));
    await openHome(tester);
    await tester.scrollUntilVisible(find.text('Tekrar dene'), 100);
    await tester.pumpAndSettle();
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);
    when(() => harness.agents.countActive('o1')).thenAnswer((_) async => 1);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    // The numbers are where the top of the error was.
    await tester.scrollUntilVisible(find.text('1'), -50);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('geri tuşu önce ana sayfaya döner', (tester) async {
    await openHome(tester);
    await tester.tap(find.text('Emlakçılar'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 2);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 0);
  });

  testWidgets('600 dp ve üzerinde yan menü çıkar, sayfa korunur', (
    tester,
  ) async {
    await openHome(tester);
    await tester.tap(find.text('Emlakçılar'));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(900, 600);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Ofisinizde henüz emlakçı yok.'), findsOneWidget);
    verify(() => harness.agents.active('o1', after: any(named: 'after')))
        .called(1);
  });
}
