import 'package:flutter/foundation.dart';

import 'property.dart';

enum PropertySort {
  newest('En yeni'),
  cheapest('Fiyat, artan'),
  mostExpensive('Fiyat, azalan');

  const PropertySort(this.label);

  final String label;
}

/// What a user looks for among the published properties (FR-SRC-02). Null
/// means "any".
@immutable
class PropertyFilter {
  const PropertyFilter({
    this.transactionType,
    this.propertyType,
    this.cityId,
    this.districtId,
    this.roomLayout,
    this.minPrice,
    this.maxPrice,
    this.minArea,
    this.minBedrooms = 0,
    this.sort = PropertySort.newest,
  });

  final TransactionType? transactionType;
  final PropertyType? propertyType;
  final String? cityId;
  final String? districtId;
  final String? roomLayout;
  final int? minPrice;
  final int? maxPrice;
  final int? minArea;

  /// Set by a request of a customer, not by the filter page.
  final int minBedrooms;
  final PropertySort sort;

  /// Number shown on the filter button. The order is not a filter.
  int get count => [
    transactionType,
    propertyType,
    // A district is a part of its city.
    cityId,
    roomLayout,
    minPrice ?? maxPrice,
    minArea,
  ].nonNulls.length;

  bool get isEmpty => count == 0;

  /// The conditions that the server does not check for every order (K48).
  bool fitsNumbers(PropertyContent content) =>
      content.price >= (minPrice ?? 0) &&
      content.price <= (maxPrice ?? content.price) &&
      content.areaM2 >= (minArea ?? 0) &&
      RoomLayouts.bedrooms(content.roomLayout) >= minBedrooms;

  PropertyFilter withTransactionType(TransactionType? type) => PropertyFilter(
    transactionType: type,
    propertyType: propertyType,
    cityId: cityId,
    districtId: districtId,
    roomLayout: roomLayout,
    minPrice: minPrice,
    maxPrice: maxPrice,
    minArea: minArea,
    minBedrooms: minBedrooms,
    sort: sort,
  );

  List<Object?> get _values => [
    transactionType,
    propertyType,
    cityId,
    districtId,
    roomLayout,
    minPrice,
    maxPrice,
    minArea,
    minBedrooms,
    sort,
  ];

  @override
  bool operator ==(Object other) =>
      other is PropertyFilter && listEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values);
}
