import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../models/customer_request.dart';
import '../models/property.dart';
import 'guarded_transaction.dart';

/// The `customer_requests` collection (FR-REQ).
class RequestRepository {
  RequestRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection(Collections.customerRequests);

  /// Open requests of a customer, the latest first (K64).
  Future<List<CustomerRequest>> mine(String customerId) => guard(() async {
    final found = await _requests
        .where('customerId', isEqualTo: customerId)
        .get();
    return [
        for (final document in found.docs)
          CustomerRequest.fromMap(document.id, document.data()),
      ]
      ..removeWhere((request) => request.status == RequestStatus.closed)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  });

  Future<CustomerRequest> read(String id) => guard(() async {
    final data = (await _requests.doc(id).get()).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return CustomerRequest.fromMap(id, data);
  });

  /// BR-16: Writes to the first free place.
  Future<void> add(String customerId, RequestContent content) =>
      _firestore.guardedTransaction((transaction) async {
        for (var number = 1; number <= CustomerRequest.limit; number++) {
          final place = _requests.doc(CustomerRequest.idOf(customerId, number));
          final data = (await transaction.get(place)).data();
          if (data != null && data['status'] != RequestStatus.closed.id) {
            continue;
          }
          transaction.set(place, {
            ...content.toMap(),
            'customerId': customerId,
            'status': RequestStatus.active.id,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
          return;
        }
        throw AppException.rule(
          'En fazla ${CustomerRequest.limit} talebiniz olabilir. Önce birini '
          'kapatın.',
        );
      });

  Future<void> update(String id, RequestContent content) =>
      _firestore.guardedTransaction(
        (transaction) async => transaction.update(_requests.doc(id), {
          ...content.toMap(),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  Future<void> changeStatus(String id, RequestStatus status) =>
      _firestore.guardedTransaction(
        (transaction) async => transaction.update(_requests.doc(id), {
          'status': status.id,
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  /// Active requests that [property] fits (FR-REQ-04). The server checks the
  /// kind, the city and the lowest price; the app checks the rest (K65).
  Future<List<CustomerRequest>> matching(PropertyContent property) =>
      guard(() async {
        final found = await _requests
            .where('status', isEqualTo: RequestStatus.active.id)
            .where('transactionType', isEqualTo: property.transactionType.id)
            .where('propertyType', isEqualTo: property.propertyType.id)
            .where('cityId', isEqualTo: property.cityId)
            .where('minPrice', isLessThanOrEqualTo: property.price)
            .orderBy('minPrice', descending: true)
            .limit(50)
            .get();
        return [
          for (final document in found.docs)
            CustomerRequest.fromMap(document.id, document.data()),
        ].where((request) => request.content.fits(property)).toList();
      });
}
