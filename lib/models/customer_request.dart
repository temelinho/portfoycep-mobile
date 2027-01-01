import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import 'property.dart';
import 'property_filter.dart';

enum RequestStatus {
  active('active', 'Etkin'),
  paused('paused', 'Duraklatıldı'),
  closed('closed', 'Kapatıldı');

  const RequestStatus(this.id, this.label);

  final String id;
  final String label;

  static RequestStatus? tryParse(Object? id) =>
      values.where((status) => status.id == id).firstOrNull;
}

/// The property that a customer looks for (FR-REQ-01).
@immutable
class RequestContent {
  const RequestContent({
    required this.transactionType,
    required this.propertyType,
    required this.cityId,
    required this.cityName,
    required this.maxPrice,
    this.districtId,
    this.districtName,
    this.minPrice = 0,
    this.minBedrooms = 0,
  });

  final TransactionType transactionType;
  final PropertyType propertyType;
  final String cityId;
  final String cityName;

  /// Null means every district.
  final String? districtId;
  final String? districtName;
  final int minPrice;
  final int maxPrice;
  final int minBedrooms;

  /// The same conditions as in Security Rules.
  bool fits(PropertyContent property) =>
      property.transactionType == transactionType &&
      property.propertyType == propertyType &&
      property.cityId == cityId &&
      (districtId == null || property.districtId == districtId) &&
      property.price >= minPrice &&
      property.price <= maxPrice &&
      RoomLayouts.bedrooms(property.roomLayout) >= minBedrooms;

  PropertyFilter get filter => PropertyFilter(
    transactionType: transactionType,
    propertyType: propertyType,
    cityId: cityId,
    districtId: districtId,
    minPrice: minPrice,
    maxPrice: maxPrice,
    minBedrooms: minBedrooms,
  );

  String get title =>
      '${transactionType.label} ${propertyType.label.toLowerCase()}';

  String get place =>
      districtName == null ? cityName : '$districtName, $cityName';

  String get priceText => minPrice == 0
      ? 'En çok ${Formatters.money(maxPrice)}'
      : '${Formatters.grouped(minPrice)} – ${Formatters.money(maxPrice)}';

  Map<String, Object?> toMap() => {
    'transactionType': transactionType.id,
    'propertyType': propertyType.id,
    'cityId': cityId,
    'cityName': cityName,
    'districtId': districtId,
    'districtName': districtName,
    'minPrice': minPrice,
    'maxPrice': maxPrice,
    'minBedrooms': minBedrooms,
  };
}

/// A `customer_requests` document. It holds no name or phone (FR-REQ-04).
@immutable
class CustomerRequest {
  const CustomerRequest({
    required this.id,
    required this.customerId,
    required this.status,
    required this.content,
    required this.createdAt,
  });

  factory CustomerRequest.fromMap(String id, Map<String, dynamic> data) {
    final status = RequestStatus.tryParse(data['status']);
    final transactionType = TransactionType.tryParse(data['transactionType']);
    final propertyType = PropertyType.tryParse(data['propertyType']);
    if (data
        case {
          'customerId': final String customerId,
          'cityId': final String cityId,
          'cityName': final String cityName,
          'districtId': final String? districtId,
          'districtName': final String? districtName,
          'minPrice': final int minPrice,
          'maxPrice': final int maxPrice,
          'minBedrooms': final int minBedrooms,
          'createdAt': final Timestamp createdAt,
        }
        when status != null &&
            transactionType != null &&
            propertyType != null) {
      return CustomerRequest(
        id: id,
        customerId: customerId,
        status: status,
        createdAt: createdAt.toDate(),
        content: RequestContent(
          transactionType: transactionType,
          propertyType: propertyType,
          cityId: cityId,
          cityName: cityName,
          districtId: districtId,
          districtName: districtName,
          minPrice: minPrice,
          maxPrice: maxPrice,
          minBedrooms: minBedrooms,
        ),
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-request-document');
  }

  /// BR-16
  static const limit = 5;

  static String idOf(String customerId, int number) => '${customerId}_$number';

  final String id;
  final String customerId;
  final RequestStatus status;
  final RequestContent content;
  final DateTime createdAt;

  /// From 1 to [limit].
  String get number => id.substring(id.lastIndexOf('_') + 1);
}
