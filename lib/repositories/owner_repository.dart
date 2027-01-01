import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/owner.dart';
import '../models/portfolio_scope.dart';
import '../models/property.dart';
import 'guarded_transaction.dart';
import 'paged_query.dart';
import 'scoped_query.dart';

/// The `owners` collection (FR-PRP-07).
class OwnerRepository {
  OwnerRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _owners =>
      _firestore.collection(Collections.owners);

  /// Made before writing, so that trying again adds one record (AR-21).
  String newId() => _owners.doc().id;

  /// An agent sees the records that they added.
  Future<ResultPage<Owner>> list(PortfolioScope scope, {Object? after}) =>
      _owners
          .scopedTo(scope, agentField: 'createdBy')
          .orderBy('fullName')
          .page(after, Owner.fromMap);

  Future<void> add(Owner owner) => _firestore.guardedTransaction(
    (transaction) async => transaction.set(_owners.doc(owner.id), {
      'officeId': owner.officeId,
      'createdBy': owner.createdBy,
      'fullName': owner.fullName,
      'phone': owner.phone,
      'userId': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  /// The open properties that the user manages show the new name and phone.
  Future<void> update(Owner owner, {required PortfolioScope scope}) async {
    final properties = await guard(
      () => _firestore
          .collection(Collections.properties)
          .scopedTo(scope)
          .where('ownerId', isEqualTo: owner.id)
          .where(
            'status',
            whereIn: [
              for (final status in PropertyStatus.values)
                if (status.isOpen) status.id,
            ],
          )
          .get(),
    );
    await _firestore.guardedTransaction((transaction) async {
      transaction.update(_owners.doc(owner.id), {
        'fullName': owner.fullName,
        'phone': owner.phone,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      for (final property in properties.docs) {
        transaction.update(
          property.reference
              .collection(Collections.propertyPrivate)
              .doc('details'),
          {
            'ownerName': owner.fullName,
            'ownerPhone': owner.phone,
            'updatedAt': FieldValue.serverTimestamp(),
          },
        );
      }
    });
  }
}
