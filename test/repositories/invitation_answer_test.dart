import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/agent.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/invitation_repository.dart';

import '../support/sample_data.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late InvitationRepository invitations;

  Future<Map<String, dynamic>?> dataOf(String path) async =>
      (await firestore.doc(path).get()).data();

  Future<void> seedInvitation(
    String id, {
    String role = 'agent',
    String? ownerId,
    String email = 'ayse@example.com',
    String status = 'pending',
    int day = 1,
  }) => firestore.doc('invitations/$id').set({
    'officeId': 'o1',
    'officeName': 'Yılmaz Emlak',
    'email': email,
    'role': role,
    'ownerId': ownerId,
    'status': status,
    'respondedBy': null,
    'respondedAt': null,
    'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, day)),
  });

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    invitations = InvitationRepository(firestore);
    await firestore.doc('users/u1').set({
      'fullName': 'Ayşe Yılmaz',
      'phone': '05321234567',
      'avatar': Blob(Uint8List.fromList([1, 2])),
      'role': 'customer',
      'officeId': null,
      'ownerIds': <String>[],
    });
  });

  Future<void> accept(String id, {UserRole role = UserRole.agent}) async {
    await invitations.accept(invitationOf(id, role: role), uid: 'u1');
    // The fake returns before the writes of a transaction are done.
    await pumpEventQueue();
  }

  test('TS-22: yalnızca bu adrese gelen bekleyen davetler okunur', () async {
    await seedInvitation('eski');
    await seedInvitation('yeni', day: 2);
    await seedInvitation('iptal', status: 'cancelled');
    await seedInvitation('baska', email: 'ali@example.com');
    final found = await invitations.received('ayse@example.com');
    expect(found.map((invitation) => invitation.id), ['yeni', 'eski']);
  });

  test('AC-03: danışman kabulü davet, kullanıcı ve kartı yazar', () async {
    await seedInvitation('i1');
    await accept('i1');

    final answer = (await dataOf('invitations/i1'))!;
    expect(answer['status'], 'accepted');
    expect(answer['respondedBy'], 'u1');
    final user = (await dataOf('users/u1'))!;
    expect(user['role'], 'agent');
    expect(user['officeId'], 'o1');
    expect(user['invitationId'], 'i1');

    final card = (await dataOf('agents/u1'))!;
    // The rules reject a document with a missing or extra field.
    expect(card.keys.toSet(), {
      'officeId',
      'officeName',
      'fullName',
      'phone',
      'avatar',
      'status',
      'openPropertyCount',
      'joinedAt',
      'createdAt',
      'updatedAt',
    });
    final agent = Agent.fromMap('u1', card);
    expect(agent.officeName, 'Yılmaz Emlak');
    expect(agent.fullName, 'Ayşe Yılmaz');
    expect(agent.avatar, [1, 2]);
    expect(agent.status, AgentStatus.active);
  });

  test('K27: eski kart yeniden etkinleşir, oluşturma zamanı kalır', () async {
    final createdAt = Timestamp.fromDate(DateTime.utc(2026));
    await firestore.doc('agents/u1').set({
      'officeId': 'o9',
      'status': 'left',
      'openPropertyCount': 0,
      'createdAt': createdAt,
    });
    await seedInvitation('i1');
    await accept('i1');
    final card = (await dataOf('agents/u1'))!;
    expect(card['status'], 'active');
    expect(card['officeId'], 'o1');
    expect(card['createdAt'], createdAt);
  });

  test('BR-02: mal sahibi kaydı eskilere eklenir ve bağlanır', () async {
    await firestore.doc('users/u1').update({
      'role': 'property_owner',
      'ownerIds': ['w9'],
    });
    await firestore.doc('owners/w1').set({'userId': null});
    await seedInvitation('i1', role: 'property_owner', ownerId: 'w1');
    await accept('i1', role: UserRole.propertyOwner);

    final user = (await dataOf('users/u1'))!;
    expect(user['role'], 'property_owner');
    expect(user['ownerIds'], ['w9', 'w1']);
    expect((await dataOf('owners/w1'))!['userId'], 'u1');
    expect(await dataOf('agents/u1'), isNull);
  });

  test('TS-33: iptal edilmiş davette hiçbir şey yazılmaz', () async {
    await seedInvitation('i1', status: 'cancelled');
    final throwsClosed = throwsA(
      isA<AppException>().having(
        (error) => error.message,
        'message',
        'Bu davet artık geçerli değil.',
      ),
    );
    await expectLater(accept('i1'), throwsClosed);
    await expectLater(invitations.reject('i1', uid: 'u1'), throwsClosed);
    await pumpEventQueue();
    expect((await dataOf('users/u1'))!['role'], 'customer');
    expect(await dataOf('agents/u1'), isNull);
  });

  test('AR-21: cevabı kaybolan kabul yinelenince hata vermez', () async {
    await seedInvitation('i1');
    await accept('i1');
    final card = await dataOf('agents/u1');
    await accept('i1');
    expect(await dataOf('agents/u1'), card);
  });

  test('ofis, danışmanın adresini kabul ettiği davetten bulur', () async {
    await seedInvitation('i1');
    await seedInvitation('i2', email: 'baska@example.com');
    Future<String?> emailIn(String officeId) =>
        invitations.agentEmail(officeId: officeId, agentId: 'u1');
    expect(await emailIn('o1'), isNull);
    await accept('i1');
    expect(await emailIn('o1'), 'ayse@example.com');
    expect(await emailIn('o2'), isNull);
  });

  test('ret yalnızca daveti değiştirir', () async {
    await seedInvitation('i1');
    await invitations.reject('i1', uid: 'u1');
    await pumpEventQueue();
    expect((await dataOf('invitations/i1'))!['status'], 'rejected');
    expect((await dataOf('users/u1'))!['role'], 'customer');
  });
}
