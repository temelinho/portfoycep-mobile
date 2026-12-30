import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// A `locations/{plate code}` document.
@immutable
class City {
  const City({required this.id, required this.name, required this.districts});

  factory City.fromMap(String id, Map<String, dynamic> data) {
    if (data case {
      'name': final String name,
      'districts': final List<dynamic> districts,
    }) {
      return City(
        id: id,
        name: name,
        districts: List.unmodifiable(districts.map(District.fromMap)),
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-location-document');
  }

  final String id;
  final String name;

  /// In alphabetical order.
  final List<District> districts;
}

@immutable
class District {
  const District({required this.id, required this.name});

  factory District.fromMap(dynamic data) {
    if (data case {'id': final String id, 'name': final String name}) {
      return District(id: id, name: name);
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-location-document');
  }

  /// Unique in the country, such as `44-battalgazi`.
  final String id;
  final String name;
}
