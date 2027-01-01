import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/auth_account.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/user_repository.dart';

const _account = AuthAccount(
  uid: 'u1',
  email: 'Ayse@Example.com',
  emailVerified: false,
);

void main() {
  late FakeFirebaseFirestore firestore;
  late UserRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = UserRepository(firestore);
  });

  Future<Map<String, dynamic>> document() async =>
      (await firestore.doc('users/u1').get()).data()!;

  Future<void> create([String fullName = 'Ayşe Yılmaz']) async {
    await repository.create(
      account: _account,
      accountType: AccountType.agent,
      fullName: fullName,
      phone: '05321234567',
    );
    // The fake returns before the writes of a transaction are done.
    await pumpEventQueue();
  }

  test('kayıt 04 dokümanındaki alanların hepsini yazar', () async {
    await create();
    final data = await document();

    // The rules reject a document with a missing or extra field.
    expect(data.keys.toSet(), {
      'fullName',
      'email',
      'phone',
      'role',
      'accountType',
      'officeId',
      'invitationId',
      'ownerIds',
      'avatar',
      'consentAt',
      'createdAt',
      'updatedAt',
    });
    expect(data['email'], 'ayse@example.com');
    expect(data['role'], 'customer');
    expect(data['accountType'], 'agent');
    expect(data['officeId'], isNull);
    expect(data['ownerIds'], isEmpty);
    expect(data['consentAt'], isA<Timestamp>());
  });

  test('ikinci kayıt denemesi var olan belgeyi değiştirmez', () async {
    await create();
    await create('Başka Ad');
    expect((await document())['fullName'], 'Ayşe Yılmaz');
  });

  test('profil güncellemesi yalnızca izinli alanları yazar', () async {
    await create();
    final before = await document();
    final found = await repository.watch('u1').first as UserFound;

    await repository.updateProfile(
      found.user.copyWith(
        fullName: 'Ayşe Demir',
        phone: '05551112233',
        avatar: () => Uint8List.fromList([1, 2]),
      ),
    );

    final after = await document();
    expect(after['fullName'], 'Ayşe Demir');
    expect(after['phone'], '05551112233');
    expect((after['avatar'] as Blob).bytes, [1, 2]);
    for (final field in before.keys.toSet().difference({
      'fullName',
      'phone',
      'avatar',
      'updatedAt',
    })) {
      expect(after[field], before[field], reason: field);
    }
  });

  test('TS-28: emlakçının profiliyle kartı da değişir', () async {
    await create();
    await firestore.doc('users/u1').update({'role': 'agent'});
    await firestore.doc('agents/u1').set({'fullName': 'Ayşe', 'phone': '0'});
    final found = await repository.watch('u1').first as UserFound;
    await repository.updateProfile(found.user.copyWith(phone: '05551112233'));
    await pumpEventQueue();

    final card = (await firestore.doc('agents/u1').get()).data()!;
    expect((await document())['phone'], '05551112233');
    expect(card['phone'], '05551112233');
    expect(card['fullName'], 'Ayşe Yılmaz');
  });

  test('belge canlı izlenir (AR-13)', () async {
    await create();
    final roles = repository
        .watch('u1')
        .map((document) => (document as UserFound).user.role);
    final expectation = expectLater(
      roles,
      emitsInOrder([UserRole.customer, UserRole.agent]),
    );
    await pumpEventQueue();
    await firestore.doc('users/u1').update({'role': 'agent'});
    await expectation;
  });

  test('bozuk belge AppException olarak bildirilir', () async {
    await firestore.doc('users/u1').set({'role': 'admin'});
    expect(repository.watch('u1'), emitsError(isA<AppException>()));
  });

  group('TS-09: "belge yok" kararı yalnızca sunucu cevabıyla verilir', () {
    UserDocument missing({required bool isFromCache}) =>
        UserRepository.interpret('u1', null, isFromCache: isFromCache);

    test('önbellekte bulunamadı', () {
      expect(missing(isFromCache: true), isA<UserNotCached>());
    });

    test('sunucuda yok', () {
      expect(missing(isFromCache: false), isA<UserMissing>());
    });
  });
}
