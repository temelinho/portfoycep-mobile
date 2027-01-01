import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

enum FeatureCategory {
  interior('interior', 'İç özellikler'),
  exterior('exterior', 'Dış özellikler'),
  building('building', 'Bina');

  const FeatureCategory(this.id, this.label);

  final String id;
  final String label;
}

/// A `property_features` document.
@immutable
class PropertyFeature {
  const PropertyFeature({
    required this.id,
    required this.name,
    required this.category,
    required this.order,
  });

  factory PropertyFeature.fromMap(String id, Map<String, dynamic> data) {
    final category = FeatureCategory.values
        .where((category) => category.id == data['category'])
        .firstOrNull;
    if (data case {'name': final String name, 'order': final int order}
        when category != null) {
      return PropertyFeature(
        id: id,
        name: name,
        category: category,
        order: order,
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-feature-document');
  }

  final String id;
  final String name;
  final FeatureCategory category;
  final int order;
}
