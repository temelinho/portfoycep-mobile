import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/invitation.dart';
import 'package:portfoycep/models/owner.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/invitation_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late InvitationRepository invitations;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    invitations = InvitationRepository(firestore);
    await firestore.doc('offices/o1').set({'name': 'Yılmaz Emlak'});
  });

  Future<Map<String, dynamic>?> dataOf(String path) async =>
      (await firestore.doc(path).get()).data();

  Matcher throwsMessage(String message) =>
      throwsA(isA<AppException>().having((e) => e.message, 'message', message));

  Future<void> inviteAgent(
    String id, {
    String email = 'ali@example.com',
  }) async {
    await invitations.inviteAgent(id: id, officeId: 'o1', email: email);
    // The fake returns before the writes of a transaction are done.
    await pumpEventQueue();
  }

  const owner = Owner(
    id: 'w1',
    officeId: 'o1',
    createdBy: 'u1',
    fullName: 'Hasan Kaya',
    phone: '05331234567',
  );

  Future<void> inviteOwner(String id) async {
    await invitations.inviteNewOwner(
      id: id,
      email: 'hasan@example.com',
      owner: owner,
    );
    await pumpEventQueue();
  }

  test('danışman daveti 04 dokümanındaki alanları yazar', () async {
    await inviteAgent('i1');
    final data = (await dataOf('invitations/i1'))!;
    // The rules reject a document with a missing or extra field.
    expect(data.keys.toSet(), {
      'officeId',
      'officeName',
      'email',
      'role',
      'ownerId',
      'status',
      'respondedBy',
      'respondedAt',
      'createdAt',
      'updatedAt',
    });
    expect(data['officeName'], 'Yılmaz Emlak');
    expect(data['role'], 'agent');
    expect(data['ownerId'], isNull);
  });

  test('K26: mal sahibi daveti kaydı da oluşturur', () async {
    await inviteOwner('i1');
    expect((await dataOf('invitations/i1'))!['ownerId'], 'w1');
    final data = (await dataOf('owners/w1'))!;
    expect(data.keys.toSet(), {
      'officeId',
      'createdBy',
      'fullName',
      'phone',
      'userId',
      'createdAt',
      'updatedAt',
    });
    expect(data['userId'], isNull);
  });

  test('TS-30: bekleyen davet varken yenisi oluşmaz', () async {
    await inviteAgent('i1');
    await expectLater(
      invitations.inviteAgent(
        id: 'i2',
        officeId: 'o1',
        email: 'ali@example.com',
      ),
      throwsMessage('Bu adrese bekleyen bir davetiniz var.'),
    );
    expect(await dataOf('invitations/i2'), isNull);
    expect(await invitations.countPending('o1'), 1);
  });

  test('AR-21: cevabı kaybolan gönderim yinelenince hata vermez', () async {
    await inviteAgent('i1');
    await inviteAgent('i1');
    expect(await invitations.countPending('o1'), 1);
  });

  test('iptal edilen davet yeniden iptal edilemez', () async {
    await inviteAgent('i1');
    await invitations.cancel('i1');
    await pumpEventQueue();
    expect((await dataOf('invitations/i1'))!['status'], 'cancelled');
    await expectLater(
      invitations.cancel('i1'),
      throwsMessage('Bu davet artık geçerli değil.'),
    );
  });

  test('yeniden davet aynı mal sahibi kaydını kullanır', () async {
    await inviteOwner('i1');
    await invitations.cancel('i1');
    await pumpEventQueue();
    final old = (await invitations.sent('o1', isPending: false)).items.single;

    await invitations.sendAgain(id: 'i2', invitation: old);
    await pumpEventQueue();
    final data = (await dataOf('invitations/i2'))!;
    expect(data['ownerId'], 'w1');
    expect(data['status'], 'pending');
    expect((await firestore.collection('owners').get()).docs, hasLength(1));

    await invitations.cancel('i2');
    await firestore.doc('owners/w1').update({'userId': 'u9'});
    await pumpEventQueue();
    await expectLater(
      invitations.sendAgain(id: 'i3', invitation: old),
      throwsMessage('Bu mal sahibi zaten hesabına bağlı.'),
    );
  });

  test(
    'AR-16: davetler yeniden eskiye, 20 kayıtlık sayfalarla okunur',
    () async {
      for (var i = 0; i < 25; i++) {
        await firestore.doc('invitations/p$i').set({
          'officeId': 'o1',
          'officeName': 'Yılmaz Emlak',
          'email': 'kisi$i@example.com',
          'role': 'agent',
          'ownerId': null,
          'status': i == 0 ? 'rejected' : 'pending',
          'createdAt': DateTime.utc(2026, 1, 1, i),
        });
      }
      final first = await invitations.sent('o1', isPending: true);
      expect(first.items, hasLength(20));
      expect(first.items.first.id, 'p24');
      final second = await invitations.sent(
        'o1',
        isPending: true,
        after: first.next,
      );
      expect(second.items.map((item) => item.id), ['p4', 'p3', 'p2', 'p1']);
      expect(second.next, isNull);

      final answered = await invitations.sent('o1', isPending: false);
      expect(answered.items.single.status, InvitationStatus.rejected);
      expect(answered.items.single.role, UserRole.agent);
    },
  );
}
