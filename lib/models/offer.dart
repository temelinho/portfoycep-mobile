import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

enum OfferStatus {
  pending('pending', 'Beklemede'),
  countered('countered', 'Karşı teklif'),
  accepted('accepted', 'Kabul edildi'),
  rejected('rejected', 'Reddedildi'),
  withdrawn('withdrawn', 'Geri çekildi');

  const OfferStatus(this.id, this.label);

  final String id;
  final String label;

  bool get isOpen => this == pending || this == countered;

  static OfferStatus? tryParse(Object? id) =>
      values.where((status) => status.id == id).firstOrNull;
}

/// What a party does with an offer. Each one is a row of the history.
enum OfferAction {
  offer('offer', 'Müşteri teklif verdi', OfferStatus.pending, {
    OfferStatus.countered,
  }),
  counter('counter', 'Danışman karşı teklif verdi', OfferStatus.countered, {
    OfferStatus.pending,
  }),
  approveCounter(
    'approve_counter',
    'Müşteri karşı teklifi onayladı',
    OfferStatus.pending,
    {OfferStatus.countered},
  ),
  accept('accept', 'Danışman teklifi kabul etti', OfferStatus.accepted, {
    OfferStatus.pending,
  }),
  reject('reject', 'Danışman teklifi reddetti', OfferStatus.rejected, {
    OfferStatus.pending,
    OfferStatus.countered,
  }),
  withdraw('withdraw', 'Müşteri teklifini geri çekti', OfferStatus.withdrawn, {
    OfferStatus.pending,
    OfferStatus.countered,
  });

  const OfferAction(this.id, this.label, this.result, this.from);

  final String id;
  final String label;
  final OfferStatus result;

  /// BR-11: Status in which it is possible.
  final Set<OfferStatus> from;

  static OfferAction? tryParse(Object? id) =>
      values.where((action) => action.id == id).firstOrNull;
}

/// An `offers` document: the whole bargain of a customer for a property.
@immutable
class Offer {
  const Offer({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.listPrice,
    required this.officeId,
    required this.agentId,
    required this.ownerId,
    required this.customerId,
    required this.status,
    required this.amount,
    required this.eventCount,
    required this.updatedAt,
    this.closeReason,
  });

  factory Offer.fromMap(String id, Map<String, dynamic> data) {
    final status = OfferStatus.tryParse(data['status']);
    if (data
        case {
          'propertyId': final String propertyId,
          'propertyTitle': final String propertyTitle,
          'listPrice': final int listPrice,
          'officeId': final String officeId,
          'agentId': final String agentId,
          'ownerId': final String ownerId,
          'customerId': final String customerId,
          'amount': final int amount,
          'eventCount': final int eventCount,
          'closeReason': final String? closeReason,
          'updatedAt': final Timestamp updatedAt,
        }
        when status != null) {
      return Offer(
        id: id,
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        listPrice: listPrice,
        officeId: officeId,
        agentId: agentId,
        ownerId: ownerId,
        customerId: customerId,
        status: status,
        amount: amount,
        eventCount: eventCount,
        closeReason: closeReason,
        updatedAt: updatedAt.toDate(),
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-offer-document');
  }

  /// BR-10: One document for each customer and property.
  static String idOf(String propertyId, String customerId) =>
      '${propertyId}_$customerId';

  /// [closeReason] when the property was sold or rented (BR-12).
  static const propertyClosed = 'property_closed';
  static const rejectedByAgent = 'agent';

  final String id;
  final String propertyId;

  /// Title and price of the property when the offer was made.
  final String propertyTitle;
  final int listPrice;
  final String officeId;
  final String agentId;

  /// The `owners` record of the property.
  final String ownerId;
  final String customerId;
  final OfferStatus status;

  /// The latest amount of either side.
  final int amount;

  /// Number of the latest event.
  final int eventCount;
  final String? closeReason;
  final DateTime updatedAt;

  /// BR-11: Whether the office or the customer has to answer.
  bool get waitsForAgent => status == OfferStatus.pending;
  bool get waitsForCustomer => status == OfferStatus.countered;

  bool get isClosedWithProperty => closeReason == propertyClosed;
}

/// An `offer_events` document (FR-OFR-04).
@immutable
class OfferEvent {
  const OfferEvent({
    required this.action,
    required this.amount,
    required this.createdAt,
    this.note,
  });

  factory OfferEvent.fromMap(Map<String, dynamic> data) {
    final action = OfferAction.tryParse(data['type']);
    if (data
        case {
          'amount': final int amount,
          'note': final String? note,
          'createdAt': final Timestamp createdAt,
        }
        when action != null) {
      return OfferEvent(
        action: action,
        amount: amount,
        note: note,
        createdAt: createdAt.toDate(),
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-offer-event');
  }

  final OfferAction action;
  final int amount;
  final String? note;
  final DateTime createdAt;
}
