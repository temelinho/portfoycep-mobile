import 'package:flutter/foundation.dart';

/// A property owner in the records of an office (`owners`). In this module it
/// is only created, together with an invitation (K26).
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

  final String id;
  final String officeId;
  final String createdBy;
  final String fullName;
  final String phone;

  /// The linked account, once the invitation is accepted.
  final String? userId;
}
