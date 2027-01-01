import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/favorite.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/property_filter.dart';
import 'package:portfoycep/models/user_role.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

/// TS-60 and TS-61: SCR-06, SCR-10 and the heart on SCR-07.
void main() {
  late SessionHarness harness;
  setUp(() => harness = SessionHarness());

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  PropertyFilter lastFilter() =>
      verify(() => harness.properties.search(captureAny(), after: null))
              .captured
              .last
          as PropertyFilter;

  Future<void> openSearch(WidgetTester tester) async {
    await pumpSignedIn(tester, harness);
    await tap(tester, find.text('Ara'));
  }

  testWidgets('filtre paneli seçimleri aramaya uygular', (tester) async {
    await openSearch(tester);
    expect(find.text('Henüz yayında ilan yok.'), findsOneWidget);
    await tap(tester, find.text('Filtrele'));

    await tap(tester, find.text('En yeni'));
    await tester.tap(find.text('Fiyat, artan').last);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const ValueKey('city')));
    await tester.tap(find.text('Malatya').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(field('En düşük fiyat'));
    await tester.enterText(field('En düşük fiyat'), '5000000');
    await tester.enterText(field('En yüksek fiyat'), '4000000');
    await tap(tester, find.text('Uygula'));
    expect(
      find.text('En düşük fiyat, en yüksek fiyattan büyük olamaz.'),
      findsOneWidget,
    );
    await tester.enterText(field('En yüksek fiyat'), '6000000');
    await tap(tester, find.text('Uygula'));
    expect(
      lastFilter(),
      const PropertyFilter(
        cityId: '44',
        minPrice: 5000000,
        maxPrice: 6000000,
        sort: PropertySort.cheapest,
      ),
    );
    expect(find.text('Filtrele (2)'), findsOneWidget);

    // The order stays.
    await tap(tester, find.text('Filtreleri temizle'));
    expect(lastFilter(), const PropertyFilter(sort: PropertySort.cheapest));
  });

  testWidgets('işlem türü tek dokunuşla seçilir ve kaldırılır', (tester) async {
    await openSearch(tester);
    await tap(tester, find.text('Kiralık'));
    expect(
      lastFilter(),
      const PropertyFilter(transactionType: TransactionType.forRent),
    );
    await tap(tester, find.text('Kiralık'));
    expect(lastFilter(), const PropertyFilter());
  });

  testWidgets('FR-SRC-05: ilan numarasıyla açılır', (tester) async {
    await openSearch(tester);
    final number = find.widgetWithText(TextField, 'İlan numarası');
    await tester.enterText(number, '1234');
    await tap(tester, find.byTooltip('İlanı aç'));
    expect(find.text('İlan numarası 8 hanelidir.'), findsOneWidget);
    await tester.enterText(number, '12345678');
    await tap(tester, find.byTooltip('İlanı aç'));
    expect(find.text('İlan no 12345678'), findsOneWidget);
  });

  testWidgets('K50: danışman aramayı ana sayfadan açar', (tester) async {
    when(() => harness.properties.search(any(), after: any(named: 'after')))
        .thenAnswer((_) async => ResultPage([propertyOf('10000001')]));
    await pumpSignedIn(tester, harness, role: UserRole.agent, officeId: 'o1');
    await tap(tester, find.byTooltip('İlan ara'));
    expect(find.text('Merkezde 3+1 daire'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
    await tap(tester, find.text('Ana sayfa'));
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
  });

  testWidgets('ana sayfadaki son ilan ayrıntıyı açar', (tester) async {
    when(harness.properties.latest)
        .thenAnswer((_) async => [propertyOf('10000001')]);
    await pumpSignedIn(tester, harness);
    await tester.scrollUntilVisible(
      find.text('4.250.000 TL'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.text('4.250.000 TL'));
    expect(find.text('İlan no 10000001'), findsOneWidget);
  });

  testWidgets('kalp düğmesi favoriye ekler ve çıkarır', (tester) async {
    final router = await pumpSignedIn(tester, harness);
    router.push(AppRoutes.propertyPath('10000001')).ignore();
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Favorilere ekle'));
    verify(() => harness.favorites.add('u1', any())).called(1);
    await tap(tester, find.byTooltip('Favorilerden çıkar'));
    verify(() => harness.favorites.remove('u1', '10000001')).called(1);
    expect(find.byTooltip('Favorilere ekle'), findsOneWidget);
  });

  testWidgets('danışman kalp düğmesi görmez', (tester) async {
    final router = await pumpSignedIn(
      tester,
      harness,
      role: UserRole.agent,
      officeId: 'o1',
    );
    router.push(AppRoutes.propertyPath('10000001')).ignore();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Favorilere ekle'), findsNothing);
  });

  testWidgets('yayından kalkan favori açıklanır ve çıkarılır', (tester) async {
    var items = [
      Favorite(
        propertyId: '10000001',
        propertyTitle: 'Merkezde 3+1 daire',
        property: propertyOf('10000001'),
      ),
      const Favorite(propertyId: '10000002', propertyTitle: 'Eski villa'),
    ];
    when(() => harness.favorites.list('u1', after: any(named: 'after')))
        .thenAnswer((_) async => ResultPage(items));
    await pumpSignedIn(tester, harness);
    await tap(tester, find.text('Favoriler'));
    expect(find.text('Eski villa'), findsOneWidget);
    expect(find.text('İlan yayında değil'), findsOneWidget);

    items = [items.first];
    await tap(tester, find.byTooltip('Favorilerden çıkar').last);
    verify(() => harness.favorites.remove('u1', '10000002')).called(1);
    expect(find.text('Eski villa'), findsNothing);
    expect(find.text('Merkezde 3+1 daire'), findsOneWidget);
  });
}
