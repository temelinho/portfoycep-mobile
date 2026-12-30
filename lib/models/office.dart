import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// An `offices` document.
@immutable
class Office {
  const Office({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.cityId,
    required this.districtId,
    required this.ownerId,
  });

  factory Office.fromMap(String id, Map<String, dynamic> data) {
    if (data case {
      'name': final String name,
      'phone': final String phone,
      'address': final String address,
      'cityId': final String cityId,
      'districtId': final String districtId,
      'ownerId': final String ownerId,
    }) {
      return Office(
        id: id,
        name: name,
        phone: phone,
        address: address,
        cityId: cityId,
        districtId: districtId,
        ownerId: ownerId,
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-office-document');
  }

  final String id;
  final String name;
  final String phone;
  final String address;
  final String cityId;
  final String districtId;
  final String ownerId;

  @override
  bool operator ==(Object other) =>
      other is Office &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.address == address &&
      other.cityId == cityId &&
      other.districtId == districtId &&
      other.ownerId == ownerId;

  @override
  int get hashCode =>
      Object.hash(id, name, phone, address, cityId, districtId, ownerId);
}
