import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// A property owner in the records of an office (`owners`).
@immutable
class Owner {
  const Owner({
    required this.id,
    required this.officeId,
    required this.createdBy,
    required this.fullName,
    required this.phone,
    this.userId,
  });

  factory Owner.fromMap(String id, Map<String, dynamic> data) {
    if (data case {
      'officeId': final String officeId,
      'createdBy': final String createdBy,
      'fullName': final String fullName,
      'phone': final String phone,
      'userId': final String? userId,
    }) {
      return Owner(
        id: id,
        officeId: officeId,
        createdBy: createdBy,
        fullName: fullName,
        phone: phone,
        userId: userId,
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-owner-document');
  }

  final String id;
  final String officeId;
  final String createdBy;
  final String fullName;
  final String phone;

  /// The linked account, once the invitation is accepted.
  final String? userId;
}
