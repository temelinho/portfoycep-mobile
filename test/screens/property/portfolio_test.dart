import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/portfolio_scope.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/user_role.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

/// TS-56: SCR-09 and the numbers on the home page.
void main() {
  late SessionHarness harness;
  setUp(() => harness = SessionHarness());

  void whenPortfolio(Map<PropertyStatus, Property> properties) {
    when(
      () => harness.properties.portfolio(
        any(),
        statuses: any(named: 'statuses'),
        after: any(named: 'after'),
      ),
    ).thenAnswer((call) async {
      final statuses = call.namedArguments[#statuses] as Set<PropertyStatus>;
      return ResultPage([for (final status in statuses) ?properties[status]]);
    });
  }

  /// The tabs scroll on a narrow screen.
  Future<void> openTab(WidgetTester tester, String label) async {
    final tab = find.widgetWithText(Tab, label);
    await tester.ensureVisible(tab);
    await tester.pumpAndSettle();
    await tester.tap(tab);
    await tester.pumpAndSettle();
  }

  testWidgets('sayılar ve sekmeler ilanları duruma göre ayırır', (
    tester,
  ) async {
    const agent = PortfolioScope(officeId: 'o1', agentId: 'u1');
    when(() => harness.properties.count(agent, PropertyStatus.draft))
        .thenAnswer((_) async => 7);
    whenPortfolio({
      PropertyStatus.published: propertyOf('10000001'),
      PropertyStatus.draft: propertyOf(
        '10000002',
        status: PropertyStatus.draft,
        content: contentOf(title: 'Bahçeli müstakil ev'),
      ),
      PropertyStatus.sold: propertyOf(
        '10000003',
        status: PropertyStatus.sold,
        content: contentOf(title: 'Göl manzaralı villa'),
      ),
    });
    await pumpSignedIn(tester, harness, role: UserRole.agent, officeId: 'o1');
    await tester.scrollUntilVisible(find.text('7'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('7'));
    await tester.pumpAndSettle();
    expect(find.text('Bahçeli müstakil ev'), findsOneWidget);

    await openTab(tester, 'Yayında');
    expect(find.text('Merkezde 3+1 daire'), findsOneWidget);
    expect(find.text('Bahçeli müstakil ev'), findsNothing);

    await openTab(tester, 'Kapanan');
    expect(find.text('Göl manzaralı villa'), findsOneWidget);
    expect(find.text('Satıldı'), findsOneWidget);
  });

  testWidgets('durumu değişen ilan listeden hemen düşer', (tester) async {
    whenPortfolio({PropertyStatus.published: propertyOf('10000001')});
    await pumpSignedIn(tester, harness, role: UserRole.agent, officeId: 'o1');
    await tester.tap(find.text('Portföy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Merkezde 3+1 daire'));
    await tester.pumpAndSettle();

    whenPortfolio({});
    await tester.tap(find.text('Satıldı yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Satıldı yap').last);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Yayında ilan yok.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'İlan ekle'), findsWidgets);
  });

  testWidgets('ofis yöneticisi danışmanın ilanlarını açar', (tester) async {
    when(() => harness.agents.active('o1', after: any(named: 'after')))
        .thenAnswer((_) async => ResultPage([agentOf('a1')]));
    await pumpSignedIn(
      tester,
      harness,
      role: UserRole.officeOwner,
      officeId: 'o1',
    );
    await tester.tap(find.text('Danışmanlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali Demir'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('İlanları'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İlanları'));
    await tester.pumpAndSettle();
    expect(find.text('Danışmanın ilanları'), findsOneWidget);
    await openTab(tester, 'Taslak');
    verify(
      () => harness.properties.portfolio(
        const PortfolioScope(officeId: 'o1', agentId: 'a1'),
        statuses: {PropertyStatus.draft},
        after: null,
      ),
    ).called(1);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('İlanları'), findsOneWidget);
  });

  testWidgets('FR-PRP-08: mal sahibi bütün mülklerini görür', (tester) async {
    when(() => harness.properties.ofOwner(['w1', 'w2'])).thenAnswer(
      (_) async => [
        propertyOf('10000001'),
        propertyOf('10000002', status: PropertyStatus.passive),
      ],
    );
    await pumpSignedIn(
      tester,
      harness,
      role: UserRole.propertyOwner,
      ownerIds: ['w1', 'w2'],
    );
    await tester.tap(find.text('Mülklerim'));
    await tester.pumpAndSettle();
    expect(find.text('Yayında'), findsOneWidget);
    expect(find.text('Pasif'), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
  });
}
