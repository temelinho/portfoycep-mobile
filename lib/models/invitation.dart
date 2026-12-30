import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import 'user_role.dart';

enum InvitationStatus {
  pending('pending', 'Beklemede'),
  accepted('accepted', 'Kabul edildi'),
  rejected('rejected', 'Reddedildi'),
  cancelled('cancelled', 'İptal edildi');

  const InvitationStatus(this.id, this.label);

  final String id;
  final String label;

  static InvitationStatus? tryParse(Object? id) {
    for (final status in values) {
      if (status.id == id) return status;
    }
    return null;
  }
}

/// An `invitations` document.
@immutable
class Invitation {
  const Invitation({
    required this.id,
    required this.officeId,
    required this.officeName,
    required this.email,
    required this.role,
    required this.status,
    required this.createdAt,
    this.ownerId,
  });

  factory Invitation.fromMap(String id, Map<String, dynamic> data) {
    final role = UserRole.tryParse(data['role']);
    final status = InvitationStatus.tryParse(data['status']);
    if (data
        case {
          'officeId': final String officeId,
          'officeName': final String officeName,
          'email': final String email,
          'ownerId': final String? ownerId,
          'createdAt': final Timestamp createdAt,
        }
        when role != null && status != null) {
      return Invitation(
        id: id,
        officeId: officeId,
        officeName: officeName,
        email: email,
        role: role,
        status: status,
        ownerId: ownerId,
        createdAt: createdAt.toDate(),
      );
    }
    throw AppException(
      AppErrorKind.unknown,
      code: 'invalid-invitation-document',
    );
  }

  final String id;
  final String officeId;
  final String officeName;
  final String email;

  /// [UserRole.agent] or [UserRole.propertyOwner].
  final UserRole role;
  final InvitationStatus status;

  /// The `owners` record that the account is linked to. Only for property
  /// owners.
  final String? ownerId;
  final DateTime createdAt;
}
