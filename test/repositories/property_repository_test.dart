import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/activity_log.dart';
import 'package:portfoycep/models/portfolio_scope.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/property_details.dart';
import 'package:portfoycep/models/property_photo.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/owner_repository.dart';
import 'package:portfoycep/repositories/photo_repository.dart';
import 'package:portfoycep/repositories/property_repository.dart';

import '../support/sample_data.dart';
import '../support/session_harness.dart';

/// TS-53: The documents that each operation of the portfolio writes.
void main() {
  const id = '10000001';
  final agent = userOf(ayse, role: UserRole.agent, officeId: 'o1');
  final office = PortfolioScope.of(
    userOf(ayse, role: UserRole.officeOwner, officeId: 'o1'),
  );
  late FakeFirebaseFirestore firestore;
  late PropertyRepository properties;
  late PhotoRepository photos;

  Matcher throwsMessage(String message) =>
      throwsA(isA<AppException>().having((e) => e.message, 'message', message));

  Future<Map<String, dynamic>> dataOf(String path) async =>
      (await firestore.doc(path).get()).data()!;

  Future<int> openCount(String uid) async =>
      (await dataOf('agents/$uid'))['openPropertyCount'] as int;

  Future<void> create([String number = id]) => properties.create(
    id: number,
    agent: agent,
    content: contentOf(),
    details: detailsOfProperty,
  );

  /// The fake returns before the writes of a transaction are done.
  Future<Property> read() async {
    await pumpEventQueue();
    return properties.read(id);
  }

  PropertyPhoto photoOf(String photoId) =>
      PropertyPhoto(id: photoId, data: Uint8List.fromList([1, 2, 3]));
  final thumb = Uint8List.fromList([9]);

  Future<Property> publish() async {
    await create();
    await photos.add(id, photoOf('0'), others: [], coverThumb: thumb);
    await properties.changeStatus(
      await read(),
      PropertyStatus.published,
      actor: agent,
    );
    return read();
  }

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    properties = PropertyRepository(firestore);
    photos = PhotoRepository(firestore);
    for (final uid in ['u1', 'a2']) {
      await firestore.doc('agents/$uid').set({
        'officeId': 'o1',
        'status': 'active',
        'openPropertyCount': 0,
      });
    }
  });

  test('ilan numarası 8 hanelidir', () {
    for (var i = 0; i < 100; i++) {
      expect(properties.newId(), matches(r'^[1-9]\d{7}$'));
    }
  });

  test('taslak, gizli belge ve sayaç birlikte yazılır', () async {
    await create();
    final saved = await read();
    expect(saved.status, PropertyStatus.draft);
    expect(saved.agentId, 'u1');
    expect(saved.officeId, 'o1');
    expect(saved.priceText, '4.250.000 TL');
    expect(saved.summary, '145 m² · 3+1 · Satılık Daire');
    expect((await dataOf('properties/$id'))['bedroomCount'], 3);
    expect((await properties.readDetails(id)).ownerName, 'Hasan Kaya');
    expect(await openCount('u1'), 1);

    // AR-21: trying again after a lost answer changes nothing.
    await create();
    await pumpEventQueue();
    expect(await openCount('u1'), 1);
  });

  test('FR-PRP-10: yeni fiyat kaydedilir, yeni başlık kaydedilmez', () async {
    await create();
    Future<void> update(PropertyContent content) async => properties.update(
      await read(),
      actor: agent,
      content: content,
      details: const PropertyDetails(
        address: 'Yeni Mahalle No: 7',
        ownerName: 'Hasan Kaya',
        ownerPhone: '05331234567',
        internalNote: 'Anahtar ofiste',
      ),
    );

    await update(contentOf(title: 'Yeni başlıklı daire'));
    expect((await read()).revision, 0);
    expect((await properties.readDetails(id)).internalNote, 'Anahtar ofiste');

    await update(contentOf(price: 4000000));
    final saved = await read();
    expect(saved.revision, 1);
    final log = (await properties.history(saved)).single;
    expect(log.change, LoggedChange.price);
    expect(log.oldValue, 4250000);
    expect(log.newValue, 4000000);
    expect(log.actorName, 'Ayşe Yılmaz');
  });

  test('BR-05: fotoğrafsız ilan yayına alınmaz', () async {
    await create();
    await expectLater(
      properties.changeStatus(
        await read(),
        PropertyStatus.published,
        actor: agent,
      ),
      throwsMessage('Yayına almak için en az bir fotoğraf ekleyin.'),
    );
  });

  test('kapanan ilan sayaçtan düşer, yeniden açılınca eklenir', () async {
    final published = await publish();
    expect(published.publishedAt, isNotNull);

    await properties.changeStatus(published, PropertyStatus.sold, actor: agent);
    final sold = await read();
    expect(sold.closedAt, isNotNull);
    expect(await openCount('u1'), 0);

    await properties.changeStatus(
      sold,
      PropertyStatus.published,
      actor: agent,
      note: 'Alıcı vazgeçti',
    );
    final reopened = await read();
    expect(reopened.closedAt, isNull);
    expect(reopened.revision, 3);
    expect(await openCount('u1'), 1);
    expect((await dataOf('activity_logs/${id}_3'))['note'], 'Alıcı vazgeçti');
  });

  test('ayrılan emlakçının ilanı yeniden açılmaz', () async {
    await properties.changeStatus(
      await publish(),
      PropertyStatus.sold,
      actor: agent,
    );
    final sold = await read();
    await firestore.doc('agents/u1').update({'status': 'left'});
    await expectLater(
      properties.changeStatus(sold, PropertyStatus.published, actor: agent),
      throwsMessage(
        'Emlakçısı ofisten ayrıldığı için bu ilan yeniden açılamaz.',
      ),
    );
  });

  test('bu sırada değişen ilanın durumu değiştirilmez', () async {
    final published = await publish();
    await firestore.doc('properties/$id').update({'status': 'sold'});
    await expectLater(
      properties.changeStatus(published, PropertyStatus.passive, actor: agent),
      throwsMessage(
        'İlanın durumu bu sırada değişti. Sayfayı yenileyip tekrar deneyin.',
      ),
    );
  });

  test('FR-PRP-09: devir iki sayacı da değiştirir', () async {
    await create();
    await properties.transfer(await read(), agentOf('a2'), actor: agent);
    final moved = await read();
    expect(moved.agentId, 'a2');
    expect((await openCount('u1'), await openCount('a2')), (0, 1));
    expect((await properties.history(moved)).single.change, LoggedChange.agent);
  });

  test('FR-PRP-06: taslak bütün belgeleriyle silinir', () async {
    await create();
    await photos.add(id, photoOf('0'), others: [], coverThumb: thumb);
    await properties.deleteDraft(await read());
    await pumpEventQueue();
    expect((await firestore.doc('properties/$id').get()).exists, isFalse);
    expect(
      (await firestore.doc('properties/$id/property_private/details').get())
          .exists,
      isFalse,
    );
    expect(await photos.all(id), isEmpty);
    expect(await openCount('u1'), 0);
  });

  test('yayındaki ilan silinmez', () async {
    await expectLater(
      properties.deleteDraft(await publish()),
      throwsMessage('Yalnızca taslak ilan silinir.'),
    );
  });

  test('FR-PRP-03: fotoğraf sırası ve kapak', () async {
    await create();
    final (first, second) = (photoOf('0'), photoOf('1'));
    await photos.add(id, first, others: [], coverThumb: thumb);
    await photos.add(id, second, others: [first]);
    await pumpEventQueue();
    expect((await photos.all(id)).map((photo) => photo.id), ['0', '1']);

    final newThumb = Uint8List.fromList([8]);
    await photos.arrange(id, [second, first], coverThumb: newThumb);
    expect((await read()).coverThumb, newThumb);
    expect((await photos.all(id)).map((photo) => photo.id), ['1', '0']);

    await photos.arrange(id, [second], removed: first);
    expect((await read()).imageCount, 1);
    await photos.arrange(id, [], removed: second);
    final empty = await read();
    expect(empty.imageCount, 0);
    expect(empty.coverThumb, isNull);
  });

  test('portföy; kapsam ve duruma göre süzülür', () async {
    Future<void> add(String number, String agentId, String status) async {
      await create(number);
      await pumpEventQueue();
      await firestore.doc('properties/$number').update({
        'agentId': agentId,
        'status': status,
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(int.parse(number)),
      });
    }

    await add('10000001', 'u1', 'published');
    await add('10000002', 'u1', 'sold');
    await add('10000003', 'a2', 'rented');
    Future<List<String>> list(
      PortfolioScope scope,
      Set<PropertyStatus> statuses,
    ) async => [
      for (final property in (await properties.portfolio(
        scope,
        statuses: statuses,
      )).items)
        property.id,
    ];
    const closed = {PropertyStatus.sold, PropertyStatus.rented};
    expect(await list(office, closed), ['10000003', '10000002']);
    expect(await list(PortfolioScope.of(agent), closed), ['10000002']);
    expect(await properties.count(office, PropertyStatus.published), 1);
    expect(await properties.ofOwner(['w1']), hasLength(3));
    expect(await properties.ofOwner([]), isEmpty);
  });

  test(
    'FR-PRP-07: mal sahibinin yeni telefonu açık ilanlara yazılır',
    () async {
      final owners = OwnerRepository(firestore);
      await owners.add(ownerOf('w1'));
      await create();
      await pumpEventQueue();
      await owners.update(
        ownerOf('w1', fullName: 'Hasan Kayaoğlu'),
        scope: PortfolioScope.of(agent),
      );
      await pumpEventQueue();
      expect(
        (await owners.list(office)).items.single.fullName,
        'Hasan Kayaoğlu',
      );
      expect((await properties.readDetails(id)).ownerName, 'Hasan Kayaoğlu');
    },
  );
}
