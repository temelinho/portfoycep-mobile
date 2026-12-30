import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../models/invitation.dart';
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

  /// Waiting invitations show the name of the office, so a new name is
  /// written there as well (K29).
  Future<void> update(Office office) async {
    final isRenamed = (await read(office.id)).name != office.name;
    final invitations = isRenamed
        ? await guard(
            () => _firestore
                .collection(Collections.invitations)
                .where('officeId', isEqualTo: office.id)
                .where('status', isEqualTo: InvitationStatus.pending.id)
                .get(),
          )
        : null;

    await _firestore.guardedTransaction((transaction) async {
      final waiting = <DocumentReference>[];
      for (final document in [...?invitations?.docs]) {
        // Answered since the query? Then it does not change any more.
        final current = await transaction.get(document.reference);
        if (current.data()?['status'] == InvitationStatus.pending.id) {
          waiting.add(document.reference);
        }
      }

      transaction.update(_offices.doc(office.id), _details(office));
      for (final invitation in waiting) {
        transaction.update(invitation, {
          'officeName': office.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  static Map<String, dynamic> _details(Office office) => {
    'name': office.name,
    'phone': office.phone,
    'address': office.address,
    'cityId': office.cityId,
    'districtId': office.districtId,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
