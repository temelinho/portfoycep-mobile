import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/repositories/agent_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late AgentRepository agents;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    agents = AgentRepository(firestore);
  });

  Future<Map<String, dynamic>> dataOf(String path) async =>
      (await firestore.doc(path).get()).data()!;

  Future<void> seedAgent(
    String id, {
    String fullName = 'Ali Demir',
    String officeId = 'o1',
    String status = 'active',
    int openPropertyCount = 0,
  }) async {
    await firestore.doc('users/$id').set({
      'role': 'agent',
      'officeId': officeId,
      'fullName': fullName,
    });
    await firestore.doc('agents/$id').set({
      'officeId': officeId,
      'officeName': 'Yılmaz Emlak',
      'fullName': fullName,
      'phone': '05321234567',
      'avatar': null,
      'status': status,
      'openPropertyCount': openPropertyCount,
      'joinedAt': Timestamp.fromDate(DateTime.utc(2026, 12, 22, 11)),
    });
  }

  test('yalnızca ofisin etkin danışmanları ada göre gelir', () async {
    await seedAgent('a1', fullName: 'Veli Kaya');
    await seedAgent('a2');
    await seedAgent('a3', status: 'left');
    await seedAgent('a4', officeId: 'o2');
    final page = await agents.active('o1');
    expect(page.items.map((agent) => agent.id), ['a2', 'a1']);
    expect(page.next, isNull);
    expect(await agents.countActive('o1'), 2);
  });

  test('FR-OFF-07: çıkarma, kartı kapatır ve rolü müşteri yapar', () async {
    await seedAgent('a1');
    await agents.remove(await agents.read('a1'));
    // The fake returns before the writes of a transaction are done.
    await pumpEventQueue();
    expect((await dataOf('agents/a1'))['status'], 'left');
    final user = await dataOf('users/a1');
    expect(user['role'], 'customer');
    expect(user['officeId'], isNull);
    expect(user['fullName'], 'Ali Demir');
  });

  test('ilan eklenmiş veya ayrılmış danışman çıkarılmaz', () async {
    Matcher throwsMessage(String message) => throwsA(
      isA<AppException>().having((e) => e.message, 'message', message),
    );
    await seedAgent('a1');
    final agent = await agents.read('a1');

    await firestore.doc('agents/a1').update({'openPropertyCount': 3});
    await expectLater(
      agents.remove(agent),
      throwsMessage('Önce 3 ilanını başka bir danışmana devredin.'),
    );
    await firestore.doc('agents/a1').update({'status': 'left'});
    await expectLater(
      agents.remove(agent),
      throwsMessage('Bu danışman artık ofisinizde değil.'),
    );
    await pumpEventQueue();
    expect((await dataOf('users/a1'))['role'], 'agent');
  });
}
