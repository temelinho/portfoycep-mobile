import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../models/office.dart';
import '../models/user_role.dart';
import 'guarded_transaction.dart';

/// The `offices` collection.
class OfficeRepository {
  OfficeRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _offices =>
      _firestore.collection(Collections.offices);

  /// Made before writing, so that trying again cannot create a second office
  /// (AR-21).
  String newId() => _offices.doc().id;

  Future<Office> read(String id) => guard(() async {
    final data = (await _offices.doc(id).get()).data();
    if (data == null) throw AppException(AppErrorKind.notFound);
    return Office.fromMap(id, data);
  });

  /// Creates the office and makes its customer the office owner at once
  /// (docs/06-authentication-authorization.md, section 2).
  Future<void> found(Office office) => _firestore.guardedTransaction((
    transaction,
  ) async {
    final user = _firestore.collection(Collections.users).doc(office.ownerId);
    final current = (await transaction.get(user)).data();
    // Already done by an earlier try whose answer was lost.
    if (current?['officeId'] == office.id) return;
    if (current?['role'] != UserRole.customer.id) {
      throw AppException(AppErrorKind.permissionDenied);
    }

    transaction
      ..set(_offices.doc(office.id), {
        ..._details(office),
        'ownerId': office.ownerId,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..update(user, {
        'role': UserRole.officeOwner.id,
        'officeId': office.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });
  });

  Future<void> update(Office office) =>
      _firestore.guardedTransaction((transaction) async {
        transaction.update(_offices.doc(office.id), _details(office));
      });

  static Map<String, dynamic> _details(Office office) => {
    'name': office.name,
    'phone': office.phone,
    'address': office.address,
    'cityId': office.cityId,
    'districtId': office.districtId,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
