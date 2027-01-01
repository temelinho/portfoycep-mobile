import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/app_user.dart';
import '../models/customer.dart';
import '../models/appointment.dart' show CustomerContact;
import '../models/offer.dart';
import '../models/property.dart';
import '../models/record_scope.dart';
import 'guarded_transaction.dart';
import 'property_repository.dart';
import 'record_query.dart';

/// The `offers` collection with its history.
class OfferRepository {
  OfferRepository(this._firestore, this._properties);

  final FirebaseFirestore _firestore;
  final PropertyRepository _properties;

  CollectionReference<Map<String, dynamic>> get _offers =>
      _firestore.collection(Collections.offers);

  CollectionReference<Map<String, dynamic>> _events(String id) =>
      _offers.doc(id).collection(Collections.offerEvents);

  DocumentReference<Map<String, dynamic>> _contact(String id) =>
      _offers.doc(id).collection(Collections.offerPrivate).doc('contact');

  static List<String> _statuses({required bool isOpen}) => [
    for (final status in OfferStatus.values)
      if (status.isOpen == isOpen) status.id,
  ];

  /// K58: Open or closed offers, the latest change first.
  Future<ResultPage<Offer>> list(
    RecordScope scope, {
    required bool isOpen,
    Object? after,
  }) => _offers.pageOf(
    scope,
    after: after,
    narrow: (query) => query
        .where('status', whereIn: _statuses(isOpen: isOpen))
        .orderBy('updatedAt', descending: true),
    parse: Offer.fromMap,
    compare: (a, b) => b.updatedAt.compareTo(a.updatedAt),
  );

  /// FR-CRM-03: What a user of the app did with one agent, the latest first.
  Future<List<Offer>> ofCustomer(Customer customer) => guard(() async {
    final found = await _offers
        .where('officeId', isEqualTo: customer.officeId)
        .where('agentId', isEqualTo: customer.agentId)
        .where('customerId', isEqualTo: customer.userId)
        .limit(50)
        .get();
    return [
      for (final document in found.docs)
        Offer.fromMap(document.id, document.data()),
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  });

  Future<Offer> read(String id) => guard(() async {
    final data = (await _offers.doc(id).get()).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return Offer.fromMap(id, data);
  });

  /// The offer of a customer for a property, if there is one.
  Future<Offer?> find(String propertyId, String customerId) => guard(() async {
    final id = Offer.idOf(propertyId, customerId);
    final data = (await _offers.doc(id).get()).data();
    return data == null ? null : Offer.fromMap(id, data);
  });

  /// Not for the property owner.
  Future<CustomerContact> readContact(String id) => guard(() async {
    final data = (await _contact(id).get()).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return CustomerContact.fromMap(data);
  });

  /// FR-OFR-04, the first event first.
  Future<List<OfferEvent>> history(String id) => guard(() async {
    final found = await _events(id).orderBy('createdAt').get();
    return [for (final event in found.docs) OfferEvent.fromMap(event.data())];
  });

  /// FR-OFR-01: The first offer, or a new one after a closed bargain. Returns
  /// the saved offer.
  Future<Offer> make(
    Property property, {
    required AppUser customer,
    required int amount,
    String? note,
  }) async {
    final id = Offer.idOf(property.id, customer.id);
    await _firestore.guardedTransaction((transaction) async {
      final data = (await transaction.get(_offers.doc(id))).data();
      final current = data == null ? null : Offer.fromMap(id, data);
      if (current != null && current.status.isOpen) {
        throw AppException.rule('Bu ilanda zaten açık bir teklifiniz var.');
      }
      final eventCount = (current?.eventCount ?? 0) + 1;
      final changes = {
        'propertyTitle': property.content.title,
        'listPrice': property.content.price,
        'agentId': property.agentId,
        'status': OfferStatus.pending.id,
        'amount': amount,
        'eventCount': eventCount,
        'closeReason': null,
        'closedAt': null,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (current == null) {
        transaction
          ..set(_offers.doc(id), {
            ...changes,
            'propertyId': property.id,
            'officeId': property.officeId,
            'ownerId': property.content.ownerId,
            'customerId': customer.id,
            'createdAt': FieldValue.serverTimestamp(),
          })
          ..set(
            _contact(id),
            CustomerContact(
              name: customer.fullName,
              phone: customer.phone,
            ).toMap(),
          );
      } else {
        transaction.update(_offers.doc(id), changes);
      }
      _addEvent(
        transaction,
        id,
        eventCount,
        OfferAction.offer,
        customer,
        amount,
        note,
      );
    });
    return read(id);
  }

  /// FR-OFR-02, FR-OFR-03: Every step but the acceptance. Without [amount] the
  /// offer keeps its own. Returns the saved offer.
  Future<Offer> move(
    Offer offer,
    OfferAction action, {
    required AppUser actor,
    int? amount,
    String? note,
  }) async {
    await _firestore.guardedTransaction(
      (transaction) async =>
          (await _prepare(transaction, offer, action, actor, amount, note))(),
    );
    return read(offer.id);
  }

  /// BR-12: Closes the property in the same transaction. The other offers and
  /// the appointments follow one by one (K52).
  Future<Offer> accept(
    Offer offer,
    Property property, {
    required AppUser actor,
  }) async {
    if (property.status != PropertyStatus.published) {
      throw AppException.rule(
        'İlan yayında olmadığı için teklif kabul '
        'edilemez.',
      );
    }
    await _properties.changeStatus(
      property,
      property.content.transactionType.closedStatus,
      actor: actor,
      acceptedOfferId: offer.id,
      alongside: (transaction) =>
          _prepare(transaction, offer, OfferAction.accept, actor, null, null),
    );
    return read(offer.id);
  }

  /// Reads the offer and returns its writes.
  Future<void Function()> _prepare(
    Transaction transaction,
    Offer offer,
    OfferAction action,
    AppUser actor,
    int? amount,
    String? note,
  ) async {
    final current = await _readIn(transaction, offer.id);
    // K60: Nobody decides on an amount that they did not see.
    if (current.eventCount != offer.eventCount ||
        !action.from.contains(current.status)) {
      throw AppException.rule(
        'Teklif bu sırada değişti. Sayfayı yenileyip tekrar deneyin.',
      );
    }
    final eventCount = current.eventCount + 1;
    return () {
      transaction.update(_offers.doc(offer.id), {
        'status': action.result.id,
        'amount': amount ?? current.amount,
        'eventCount': eventCount,
        'closeReason': action == OfferAction.reject
            ? Offer.rejectedByAgent
            : null,
        'closedAt': action.result.isOpen ? null : FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _addEvent(
        transaction,
        offer.id,
        eventCount,
        action,
        actor,
        amount ?? current.amount,
        note,
      );
    };
  }

  void _addEvent(
    Transaction transaction,
    String id,
    int number,
    OfferAction action,
    AppUser actor,
    int amount,
    String? note,
  ) => transaction.set(_events(id).doc('$number'), {
    'type': action.id,
    'amount': amount,
    'actorId': actor.id,
    'actorRole': actor.role.id,
    'note': note,
    'createdAt': FieldValue.serverTimestamp(),
  });

  /// Open offers for a property.
  Future<List<Offer>> openOf(Property property, RecordScope scope) =>
      guard(() async {
        final found = await _offers
            .matching(scope.queries.single)
            .where('propertyId', isEqualTo: property.id)
            .where('status', whereIn: _statuses(isOpen: true))
            .get();
        return [
          for (final document in found.docs)
            Offer.fromMap(document.id, document.data()),
        ];
      });

  /// BR-12: The property was sold or rented with another offer. Returns
  /// whether the offer was still open.
  Future<bool> closeWithProperty(Offer offer) async {
    var isClosed = false;
    await _firestore.guardedTransaction((transaction) async {
      final current = await _readIn(transaction, offer.id);
      isClosed = current.status.isOpen;
      if (!isClosed) return;
      transaction.update(_offers.doc(offer.id), {
        'status': OfferStatus.rejected.id,
        'closeReason': Offer.propertyClosed,
        'closedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    return isClosed;
  }

  /// BR-15
  Future<void> moveTo(Offer offer, String agentId) =>
      _firestore.guardedTransaction((transaction) async {
        final current = await _readIn(transaction, offer.id);
        if (current.agentId == agentId || !current.status.isOpen) return;
        transaction.update(_offers.doc(offer.id), {
          'agentId': agentId,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

  Future<Offer> _readIn(Transaction transaction, String id) async {
    final data = (await transaction.get(_offers.doc(id))).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return Offer.fromMap(id, data);
  }
}
