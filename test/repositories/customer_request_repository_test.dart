import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/customer.dart';
import 'package:portfoycep/models/customer_request.dart';
import 'package:portfoycep/models/portfolio_scope.dart';
import 'package:portfoycep/repositories/customer_repository.dart';
import 'package:portfoycep/repositories/request_repository.dart';

import '../support/sample_data.dart';

/// TS-83: The customer book and the requests.
void main() {
  late FakeFirebaseFirestore firestore;
  late CustomerRepository customers;
  late RequestRepository requests;
  setUp(() {
    firestore = FakeFirebaseFirestore();
    customers = CustomerRepository(firestore);
    requests = RequestRepository(firestore);
  });

  test('danışman kendi müşterilerini ada göre görür', () async {
    await customers.add(customerOf('c1', fullName: 'Zeynep Ak'));
    await customers.add(customerOf('c2', fullName: 'Can Er'));
    await customers.add(customerOf('c3', agentId: 'a2'));
    final mine = await customers.list(
      const PortfolioScope(officeId: 'o1', agentId: 'u1'),
    );
    expect([for (final c in mine.items) c.fullName], ['Can Er', 'Zeynep Ak']);
    final office = await customers.list(const PortfolioScope(officeId: 'o1'));
    expect(office.items, hasLength(3));

    await customers.update(
      const Customer(
        id: 'c2',
        officeId: 'o1',
        agentId: 'u1',
        fullName: 'Can Eren',
        phone: '05359999999',
        email: 'can@example.com',
      ),
    );
    await pumpEventQueue();
    expect((await customers.read('c2')).email, 'can@example.com');
    expect(await customers.find('yok'), isNull);
  });

  test('notlar en yeniden eskiye gelir ve silinir', () async {
    for (final text in ['ilk', 'son']) {
      await customers.addNote('c1', noteId: text, text: text, createdBy: 'u1');
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(
      [for (final n in await customers.notes('c1')) n.text],
      ['son', 'ilk'],
    );
    await customers.deleteNote('c1', 'son');
    await pumpEventQueue();
    expect((await customers.notes('c1')).single.text, 'ilk');
  });

  test('BR-16: boş yere yazılır, altıncı talep açılmaz', () async {
    for (var i = 0; i < 5; i++) {
      await requests.add('m1', requestContentOf());
      await pumpEventQueue();
    }
    await expectLater(
      requests.add('m1', requestContentOf()),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          contains('En fazla 5 talebiniz olabilir'),
        ),
      ),
    );
    await requests.changeStatus('m1_3', RequestStatus.closed);
    await pumpEventQueue();
    expect(await requests.mine('m1'), hasLength(4));
    await requests.add('m1', requestContentOf(maxPrice: 7000000));
    await pumpEventQueue();
    final reused = await requests.read('m1_3');
    expect(reused.status, RequestStatus.active);
    expect(reused.content.maxPrice, 7000000);
    expect(reused.number, '3');
  });

  test('FR-REQ-04: yalnızca uyan etkin talepler bulunur', () async {
    final property = contentOf();
    for (final (uid, content) in [
      ('uyan', requestContentOf()),
      ('ucuz', requestContentOf(maxPrice: 4000000)),
      ('pahali', requestContentOf(minPrice: 4500000, maxPrice: 9000000)),
      ('genis', requestContentOf(minBedrooms: 4)),
      ('ilce', requestContentOf(districtId: '44-yesilyurt')),
      ('durak', requestContentOf()),
    ]) {
      await requests.add(uid, content);
    }
    await pumpEventQueue();
    await requests.changeStatus('durak_1', RequestStatus.paused);
    await pumpEventQueue();
    expect(
      [for (final r in await requests.matching(property)) r.customerId],
      ['uyan'],
    );
  });
}
