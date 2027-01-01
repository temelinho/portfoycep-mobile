import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import 'property.dart';

/// A `favorites/{uid}_{property number}` document with its property.
@immutable
class Favorite {
  const Favorite({
    required this.propertyId,
    required this.propertyTitle,
    this.property,
  });

  factory Favorite.fromMap(Map<String, dynamic> data, Property? property) {
    if (data case {
      'propertyId': final String propertyId,
      'propertyTitle': final String propertyTitle,
    }) {
      return Favorite(
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        property: property,
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-favorite-document');
  }

  final String propertyId;

  /// Kept to show after the property was closed.
  final String propertyTitle;

  /// Null when the property is not published any more.
  final Property? property;
}
