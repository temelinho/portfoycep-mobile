import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/offer.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/record_scope.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/offer_repository.dart';
import 'package:portfoycep/repositories/property_repository.dart';

import '../support/sample_data.dart';
import '../support/session_harness.dart';

/// TS-76: The documents that each offer operation writes.
void main() {
  const id = '10000001';
  const offerId = '10000001_u1';
  final customer = userOf(ayse);
  final agent = userOf(ayse, role: UserRole.agent, officeId: 'o1');
  late FakeFirebaseFirestore firestore;
  late PropertyRepository properties;
  late OfferRepository offers;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    properties = PropertyRepository(firestore);
    offers = OfferRepository(firestore, properties);
    await firestore.doc('agents/u1').set({
      'officeId': 'o1',
      'status': 'active',
      'openPropertyCount': 0,
    });
    await properties.create(
      id: id,
      agent: agent,
      content: contentOf(),
      details: detailsOfProperty,
    );
    await firestore.doc('properties/$id').update({
      'status': 'published',
      'imageCount': 1,
    });
  });

  Future<Offer> make({int amount = 3900000, String? note}) async => offers.make(
    await properties.read(id),
    customer: customer,
    amount: amount,
    note: note,
  );

  Future<Offer> move(
    Offer offer,
    OfferAction action, {
    int? amount,
    String? note,
  }) async {
    final saved = await offers.move(
      offer,
      action,
      actor: action == OfferAction.counter || action == OfferAction.reject
          ? agent
          : customer,
      amount: amount,
      note: note,
    );
    await pumpEventQueue();
    return saved;
  }

  Matcher throwsText(String text) => throwsA(
    isA<AppException>().having((e) => e.message, 'message', contains(text)),
  );

  test('teklif, hareketi ve iletişimi birlikte yazılır', () async {
    expect(await offers.find(id, customer.id), isNull);
    final offer = await make(note: 'Peşin');
    expect(offer.id, offerId);
    expect(offer.status, OfferStatus.pending);
    expect(offer.listPrice, 4250000);
    expect(offer.eventCount, 1);
    final events = await offers.history(offerId);
    expect(events.single.note, 'Peşin');
    expect((await offers.readContact(offerId)).phone, customer.phone);
    expect((await offers.find(id, customer.id))?.amount, 3900000);
  });

  test('BR-10: açık teklif varken ikincisi verilemez', () async {
    await make();
    await expectLater(make(), throwsText('zaten açık bir teklifiniz var'));
  });

  test('FR-OFR-04: pazarlık geçmişte sırayla kalır', () async {
    var offer = await make();
    offer = await move(offer, OfferAction.counter, amount: 4100000);
    expect(offer.status, OfferStatus.countered);
    expect(offer.amount, 4100000);
    offer = await move(offer, OfferAction.approveCounter);
    expect(offer.status, OfferStatus.pending);
    expect(offer.amount, 4100000);
    offer = await move(offer, OfferAction.reject, note: 'Vazgeçildi');
    expect(offer.closeReason, Offer.rejectedByAgent);
    offer = await make(amount: 4150000);
    expect(offer.status, OfferStatus.pending);
    expect(offer.closeReason, isNull);
    expect(offer.eventCount, 5);
    final events = await firestore
        .collection('offers/$offerId/offer_events')
        .get();
    expect(
      {for (final event in events.docs) event.id: event.data()['type']},
      {
        '1': 'offer',
        '2': 'counter',
        '3': 'approve_counter',
        '4': 'reject',
        '5': 'offer',
      },
    );
  });

  test('BR-11, K60: sırası gelmeyen veya eski tutara bakan durur', () async {
    final first = await make();
    await expectLater(
      move(first, OfferAction.approveCounter),
      throwsText('bu sırada değişti'),
    );
    final countered = await move(first, OfferAction.counter, amount: 4100000);
    await move(countered, OfferAction.offer, amount: 100);
    await expectLater(
      offers.accept(first, await properties.read(id), actor: agent),
      throwsText('bu sırada değişti'),
    );
    expect((await properties.read(id)).status, PropertyStatus.published);
  });

  test('BR-12: kabul ilanı kapatır, diğer teklifler sonra kapanır', () async {
    final offer = await make();
    await firestore.doc('offers/${id}_u2').set({
      ...(await firestore.doc('offers/$offerId').get()).data()!,
      'customerId': 'u2',
    });
    final accepted = await offers.accept(
      offer,
      await properties.read(id),
      actor: agent,
    );
    await pumpEventQueue();
    expect(accepted.status, OfferStatus.accepted);
    final property = await properties.read(id);
    expect(property.status, PropertyStatus.sold);
    final data = (await firestore.doc('properties/$id').get()).data()!;
    expect(data['acceptedOfferId'], offerId);
    expect(
      (await firestore.doc('agents/u1').get()).data()!['openPropertyCount'],
      0,
    );

    final open = await offers.openOf(property, RecordScope.of(agent));
    expect(open.single.customerId, 'u2');
    expect(await offers.closeWithProperty(open.single), isTrue);
    await pumpEventQueue();
    expect(await offers.closeWithProperty(open.single), isFalse);
    expect((await offers.read(open.single.id)).isClosedWithProperty, isTrue);
  });

  test('BR-14: yayında olmayan ilanda kabul edilmez', () async {
    final offer = await make();
    await expectLater(
      offers.accept(
        offer,
        propertyOf(id, status: PropertyStatus.passive),
        actor: agent,
      ),
      throwsText('İlan yayında olmadığı için'),
    );
  });

  test('K58: açık ve sonuçlanan ayrılır, BR-15: devredilir', () async {
    final scope = RecordScope.of(customer);
    final offer = await make();
    expect((await offers.list(scope, isOpen: true)).items, hasLength(1));
    expect((await offers.list(scope, isOpen: false)).items, isEmpty);
    await offers.moveTo(offer, 'a2');
    await pumpEventQueue();
    final moved = await offers.read(offerId);
    expect(moved.agentId, 'a2');
    await move(moved, OfferAction.withdraw);
    expect((await offers.list(scope, isOpen: true)).items, isEmpty);
    expect((await offers.list(scope, isOpen: false)).items, hasLength(1));
  });
}
