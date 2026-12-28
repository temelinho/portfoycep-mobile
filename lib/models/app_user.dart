import 'package:cloud_firestore/cloud_firestore.dart' show Blob;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import 'user_role.dart';

/// A `users/{uid}` document (docs/04-database-design.md, section 4).
@immutable
class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.officeId,
    this.ownerIds = const [],
    this.avatar,
  });

  /// Throws an [AppException] when the document is not in the expected form.
  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    final role = UserRole.tryParse(data['role']);
    if (data
        case {
          'fullName': final String fullName,
          'email': final String email,
          'phone': final String phone,
          'officeId': final String? officeId,
          'ownerIds': final List<dynamic> ownerIds,
          'avatar': final Blob? avatar,
        }
        when role != null && ownerIds.every((id) => id is String)) {
      return AppUser(
        id: id,
        fullName: fullName,
        email: email,
        phone: phone,
        role: role,
        officeId: officeId,
        ownerIds: List.unmodifiable(ownerIds.cast<String>()),
        avatar: avatar?.bytes,
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-user-document');
  }

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;

  /// Set only for office owners and agents.
  final String? officeId;

  /// Owner records linked to this account, possibly in several offices (BR-02).
  final List<String> ownerIds;

  /// JPEG bytes, at most 20 KB.
  final Uint8List? avatar;

  /// Only the fields that a user may change (AU-01). [avatar] is a function,
  /// so that `() => null` removes the photo and leaving it out keeps it.
  AppUser copyWith({
    String? fullName,
    String? phone,
    Uint8List? Function()? avatar,
  }) {
    return AppUser(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      officeId: officeId,
      ownerIds: ownerIds,
      avatar: avatar == null ? this.avatar : avatar(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.fullName == fullName &&
      other.email == email &&
      other.phone == phone &&
      other.role == role &&
      other.officeId == officeId &&
      listEquals(other.ownerIds, ownerIds) &&
      listEquals(other.avatar, avatar);

  @override
  int get hashCode => Object.hash(
    id,
    fullName,
    email,
    phone,
    role,
    officeId,
    Object.hashAll(ownerIds),
    avatar?.length,
  );
}
