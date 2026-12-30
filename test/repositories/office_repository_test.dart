import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/office.dart';
import 'package:portfoycep/repositories/office_repository.dart';

import '../support/sample_data.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late OfficeRepository offices;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    offices = OfficeRepository(firestore);
  });

  Future<Map<String, dynamic>?> dataOf(String path) async =>
      (await firestore.doc(path).get()).data();

  Future<void> seedUser(String role, {String? officeId}) => firestore
      .doc('users/u1')
      .set({'role': role, 'officeId': officeId, 'fullName': 'Ayşe Yılmaz'});

  Future<void> found() async {
    await offices.found(yilmazEmlak);
    // The fake returns before the writes of a transaction are done.
    await pumpEventQueue();
  }

  test('ofis kurma, ofisi ve kullanıcının rolünü birlikte yazar', () async {
    await seedUser('customer');
    await found();

    final office = (await dataOf('offices/o1'))!;
    // The rules reject a document with a missing or extra field.
    expect(office.keys.toSet(), {
      'name',
      'phone',
      'address',
      'cityId',
      'districtId',
      'ownerId',
      'createdAt',
      'updatedAt',
    });
    expect(await offices.read('o1'), yilmazEmlak);

    final user = (await dataOf('users/u1'))!;
    expect(user['role'], 'office_owner');
    expect(user['officeId'], 'o1');
    expect(user['fullName'], 'Ayşe Yılmaz');
  });

  test('AR-21: cevabı kaybolan deneme yinelenince bir şey değişmez', () async {
    await seedUser('customer');
    await found();
    final first = await dataOf('offices/o1');
    await found();
    expect(await dataOf('offices/o1'), first);
  });

  test('müşteri olmayan kullanıcıda hiçbir şey yazılmaz', () async {
    await seedUser('agent', officeId: 'o2');
    await expectLater(
      offices.found(yilmazEmlak),
      throwsA(
        isA<AppException>().having(
          (error) => error.kind,
          'kind',
          AppErrorKind.permissionDenied,
        ),
      ),
    );
    await pumpEventQueue();
    expect(await dataOf('offices/o1'), isNull);
    expect((await dataOf('users/u1'))!['officeId'], 'o2');
  });

  test('güncelleme sahibi ve oluşturma zamanını değiştirmez', () async {
    await seedUser('customer');
    await found();
    final createdAt = (await dataOf('offices/o1'))!['createdAt'];

    const changed = Office(
      id: 'o1',
      name: 'Yeni Emlak',
      phone: '08501234567',
      address: 'Atatürk Caddesi No: 2',
      cityId: '34',
      districtId: '34-kadikoy',
      ownerId: 'baskasi',
    );
    await offices.update(changed);
    await pumpEventQueue();

    final data = (await dataOf('offices/o1'))!;
    expect(data['name'], 'Yeni Emlak');
    expect(data['districtId'], '34-kadikoy');
    expect(data['ownerId'], 'u1');
    expect(data['createdAt'], createdAt);
  });

  test('K29: yeni ad bekleyen davetlere ve etkin kartlara yazılır', () async {
    await seedUser('customer');
    await found();
    for (final (id, status) in [('i1', 'pending'), ('i2', 'accepted')]) {
      await firestore.doc('invitations/$id').set({
        'officeId': 'o1',
        'officeName': 'Yılmaz Emlak',
        'status': status,
      });
    }
    for (final (id, status) in [('a1', 'active'), ('a2', 'left')]) {
      await firestore.doc('agents/$id').set({
        'officeId': 'o1',
        'officeName': 'Yılmaz Emlak',
        'status': status,
      });
    }
    await offices.update(
      const Office(
        id: 'o1',
        name: 'Yeni Emlak',
        phone: '04221234567',
        address: 'İnönü Caddesi No: 1',
        cityId: '44',
        districtId: '44-battalgazi',
        ownerId: 'u1',
      ),
    );
    await pumpEventQueue();
    expect((await dataOf('invitations/i1'))!['officeName'], 'Yeni Emlak');
    expect((await dataOf('invitations/i2'))!['officeName'], 'Yılmaz Emlak');
    expect((await dataOf('agents/a1'))!['officeName'], 'Yeni Emlak');
    expect((await dataOf('agents/a2'))!['officeName'], 'Yılmaz Emlak');
  });

  test('ofis yoksa veya bozuksa hata verir', () async {
    Matcher throwsKind(AppErrorKind kind) =>
        throwsA(isA<AppException>().having((e) => e.kind, 'kind', kind));

    await expectLater(offices.read('o1'), throwsKind(AppErrorKind.notFound));
    await firestore.doc('offices/o1').set({'name': 'Yılmaz Emlak'});
    await expectLater(offices.read('o1'), throwsKind(AppErrorKind.unknown));
  });
}
