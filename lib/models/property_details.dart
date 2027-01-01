import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// `property_private/details`: only for the agent and the office owner
/// (FR-PRP-11).
@immutable
class PropertyDetails {
  const PropertyDetails({
    required this.address,
    required this.ownerName,
    required this.ownerPhone,
    this.internalNote,
  });

  factory PropertyDetails.fromMap(Map<String, dynamic> data) {
    if (data case {
      'address': final String address,
      'ownerName': final String ownerName,
      'ownerPhone': final String ownerPhone,
      'internalNote': final String? internalNote,
    }) {
      return PropertyDetails(
        address: address,
        ownerName: ownerName,
        ownerPhone: ownerPhone,
        internalNote: internalNote,
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-details-document');
  }

  final String address;
  final String ownerName;
  final String ownerPhone;
  final String? internalNote;

  Map<String, Object?> toMap() => {
    'address': address,
    'ownerName': ownerName,
    'ownerPhone': ownerPhone,
    'internalNote': internalNote,
  };
}
