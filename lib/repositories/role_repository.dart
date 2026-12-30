import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../models/permission.dart';
import '../models/user_role.dart';

/// The `roles` collection (K12). Security Rules read the same documents.
class RoleRepository {
  RoleRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Future<Set<Permission>> permissionsOf(UserRole role) => guard(() async {
    final snapshot = await _firestore
        .collection(Collections.roles)
        .doc(role.id)
        .get();
    if (snapshot.data() case {'permissions': final List<dynamic> ids}) {
      // A newer permission that this version does not know is left out.
      return ids.map(Permission.tryParse).nonNulls.toSet();
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-role-document');
  });
}
