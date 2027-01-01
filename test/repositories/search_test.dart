import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/property_filter.dart';
import 'package:portfoycep/repositories/favorite_repository.dart';
import 'package:portfoycep/repositories/property_repository.dart';

import '../support/sample_data.dart';

/// TS-59: Search and favorites against a fake Firestore.
void main() {
  late FakeFirebaseFirestore firestore;
  late PropertyRepository properties;
  setUp(() {
    firestore = FakeFirebaseFirestore();
    properties = PropertyRepository(firestore);
  });

  Future<void> save(
    int number, {
    Map<String, Object?> changes = const {},
    PropertyStatus status = PropertyStatus.published,
  }) => firestore.doc('properties/$number').set({
    ...contentOf().toMap(),
    'officeId': 'o1',
    'agentId': 'a1',
    'status': status.id,
    'coverThumb': null,
    'imageCount': 1,
    'revision': 1,
    'publishedAt': Timestamp.fromMillisecondsSinceEpoch(number * 1000),
    'closedAt': null,
    ...changes,
  });

  Future<List<String>> search(PropertyFilter filter) async => [
    for (final property in (await properties.search(filter)).items) property.id,
  ];

  test('yalnızca yayındakiler, en yeni önce', () async {
    await save(1);
    await save(2, status: PropertyStatus.draft);
    await save(3);
    expect(await search(const PropertyFilter()), ['3', '1']);
  });

  group('filtre', () {
    setUp(() async {
      await save(1);
      await save(
        2,
        changes: {
          'transactionType': 'for_rent',
          'propertyType': 'villa',
          'cityId': '34',
          'districtId': '34-kadikoy',
          'roomLayout': '4+1',
          'price': 50000,
          'areaM2': 300,
        },
      );
    });

    for (final (name, filter) in const [
      ('işlem türü', PropertyFilter(transactionType: TransactionType.forRent)),
      ('mülk türü', PropertyFilter(propertyType: PropertyType.villa)),
      ('il', PropertyFilter(cityId: '34')),
      ('ilçe', PropertyFilter(cityId: '34', districtId: '34-kadikoy')),
      ('oda sayısı', PropertyFilter(roomLayout: '4+1')),
      ('en yüksek fiyat', PropertyFilter(maxPrice: 50000)),
      ('en küçük alan', PropertyFilter(minArea: 200)),
      (
        'hepsi birlikte',
        PropertyFilter(
          transactionType: TransactionType.forRent,
          propertyType: PropertyType.villa,
          cityId: '34',
          districtId: '34-kadikoy',
          roomLayout: '4+1',
          minPrice: 50000,
          maxPrice: 50000,
          minArea: 300,
          sort: PropertySort.cheapest,
        ),
      ),
    ]) {
      test(name, () async => expect(await search(filter), ['2']));
    }

    test('en düşük fiyat', () async {
      for (final sort in PropertySort.values) {
        expect(await search(PropertyFilter(minPrice: 50001, sort: sort)), [
          '1',
        ]);
      }
    });

    test('fiyat sıralaması', () async {
      expect(await search(const PropertyFilter(sort: PropertySort.cheapest)), [
        '2',
        '1',
      ]);
      expect(
        await search(const PropertyFilter(sort: PropertySort.mostExpensive)),
        ['1', '2'],
      );
    });
  });

  test('K48: elenenlerin yerine sonraki sayfa okunur', () async {
    for (var i = 1; i <= 50; i++) {
      // Only the oldest five are large.
      await save(i, changes: {'areaM2': i <= 5 ? 500 : 50});
    }
    expect(await search(const PropertyFilter(minArea: 400)), [
      '5',
      '4',
      '3',
      '2',
      '1',
    ]);
    final first = await properties.search(const PropertyFilter());
    expect(first.items, hasLength(20));
    final second = await properties.search(
      const PropertyFilter(),
      after: first.next,
    );
    expect(second.items.first.id, '30');
  });

  test('en yeni beş ilan', () async {
    for (var i = 1; i <= 7; i++) {
      await save(i);
    }
    expect(
      [for (final p in await properties.latest()) p.id],
      [
        '7', '6', '5', '4', '3', //
      ],
    );
  });

  test('FR-SRC-07: favori eklenir, listelenir, çıkarılır', () async {
    final favorites = FavoriteRepository(firestore);
    await save(1);
    final property = await properties.read('1');
    expect(await favorites.contains('u1', '1'), isFalse);
    await favorites.add('u1', property);
    expect(await favorites.contains('u1', '1'), isTrue);

    final found = (await favorites.list('u1')).items.single;
    expect(found.propertyTitle, 'Merkezde 3+1 daire');
    expect(found.property?.id, '1');
    expect((await favorites.list('u2')).items, isEmpty);

    await favorites.remove('u1', '1');
    expect((await favorites.list('u1')).items, isEmpty);
  });
}
