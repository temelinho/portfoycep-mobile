import 'package:cloud_firestore/cloud_firestore.dart' show Blob, Timestamp;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';

enum PropertyStatus {
  draft('draft', 'Taslak'),
  published('published', 'Yayında'),
  passive('passive', 'Pasif'),
  sold('sold', 'Satıldı'),
  rented('rented', 'Kiralandı');

  const PropertyStatus(this.id, this.label);

  final String id;
  final String label;

  /// Counts for the agent and can still be edited (BR-04).
  bool get isOpen => this == draft || this == published || this == passive;

  static PropertyStatus? tryParse(Object? id) =>
      values.where((status) => status.id == id).firstOrNull;
}

enum TransactionType {
  forSale('for_sale', 'Satılık', PropertyStatus.sold),
  forRent('for_rent', 'Kiralık', PropertyStatus.rented);

  const TransactionType(this.id, this.label, this.closedStatus);

  final String id;
  final String label;

  /// The status after a deal.
  final PropertyStatus closedStatus;

  static TransactionType? tryParse(Object? id) =>
      values.where((type) => type.id == id).firstOrNull;
}

enum PropertyType {
  apartment('apartment', 'Daire'),
  villa('villa', 'Villa'),
  detached('detached', 'Müstakil ev'),
  office('office', 'Ofis', hasRooms: false),
  shop('shop', 'Dükkân', hasRooms: false),
  land('land', 'Arsa', hasRooms: false);

  const PropertyType(this.id, this.label, {this.hasRooms = true});

  final String id;
  final String label;

  /// Whether the form asks for the number of rooms.
  final bool hasRooms;

  static PropertyType? tryParse(Object? id) =>
      values.where((type) => type.id == id).firstOrNull;
}

/// Choices of the form, such as `3+1`.
abstract final class RoomLayouts {
  static const studio = '1+0';
  static const all = [
    studio, '1+1', '2+1', '3+1', '3+2', '4+1', '4+2', '5+1', '5+2', '6+1', //
    '6+2', '7+2', '8+2', '9+2',
  ];

  static String label(String layout) =>
      layout == studio ? 'Stüdyo (1+0)' : layout;

  static int bedrooms(String? layout) => layout == null || layout == studio
      ? 0
      : int.parse(layout.split('+').first);
}

/// What the agent writes in the form (FR-PRP-02).
@immutable
class PropertyContent {
  const PropertyContent({
    required this.ownerId,
    required this.transactionType,
    required this.propertyType,
    required this.title,
    required this.description,
    required this.price,
    required this.cityId,
    required this.cityName,
    required this.districtId,
    required this.districtName,
    required this.areaM2,
    required this.roomLayout,
    required this.featureIds,
  });

  /// The `owners` record, not an account.
  final String ownerId;
  final TransactionType transactionType;
  final PropertyType propertyType;
  final String title;
  final String description;

  /// Turkish lira; monthly when the property is for rent.
  final int price;
  final String cityId;
  final String cityName;
  final String districtId;
  final String districtName;
  final int areaM2;
  final String? roomLayout;
  final List<String> featureIds;

  Map<String, Object?> toMap() => {
    'ownerId': ownerId,
    'transactionType': transactionType.id,
    'propertyType': propertyType.id,
    'title': title,
    'description': description,
    'price': price,
    'cityId': cityId,
    'cityName': cityName,
    'districtId': districtId,
    'districtName': districtName,
    'areaM2': areaM2,
    'roomLayout': roomLayout,
    'bedroomCount': RoomLayouts.bedrooms(roomLayout),
    'featureIds': featureIds,
  };
}

/// A `properties/{property number}` document.
@immutable
class Property {
  const Property({
    required this.id,
    required this.officeId,
    required this.agentId,
    required this.status,
    required this.content,
    this.coverThumb,
    this.imageCount = 0,
    this.revision = 0,
    this.publishedAt,
    this.closedAt,
  });

  factory Property.fromMap(String id, Map<String, dynamic> data) {
    final status = PropertyStatus.tryParse(data['status']);
    final transactionType = TransactionType.tryParse(data['transactionType']);
    final propertyType = PropertyType.tryParse(data['propertyType']);
    if (data
        case {
          'officeId': final String officeId,
          'agentId': final String agentId,
          'ownerId': final String ownerId,
          'title': final String title,
          'description': final String description,
          'price': final int price,
          'cityId': final String cityId,
          'cityName': final String cityName,
          'districtId': final String districtId,
          'districtName': final String districtName,
          'areaM2': final int areaM2,
          'roomLayout': final String? roomLayout,
          'featureIds': final List<dynamic> featureIds,
          'coverThumb': final Blob? coverThumb,
          'imageCount': final int imageCount,
          'revision': final int revision,
          'publishedAt': final Timestamp? publishedAt,
          'closedAt': final Timestamp? closedAt,
        }
        when status != null &&
            transactionType != null &&
            propertyType != null) {
      return Property(
        id: id,
        officeId: officeId,
        agentId: agentId,
        status: status,
        coverThumb: coverThumb?.bytes,
        imageCount: imageCount,
        revision: revision,
        publishedAt: publishedAt?.toDate(),
        closedAt: closedAt?.toDate(),
        content: PropertyContent(
          ownerId: ownerId,
          transactionType: transactionType,
          propertyType: propertyType,
          title: title,
          description: description,
          price: price,
          cityId: cityId,
          cityName: cityName,
          districtId: districtId,
          districtName: districtName,
          areaM2: areaM2,
          roomLayout: roomLayout,
          featureIds: List.unmodifiable(featureIds.cast<String>()),
        ),
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-property-document');
  }

  /// The property number: eight digits.
  final String id;
  final String officeId;
  final String agentId;
  final PropertyStatus status;
  final PropertyContent content;

  /// JPEG bytes of the first photo, at most 20 KB.
  final Uint8List? coverThumb;
  final int imageCount;

  /// Grows with every logged change (K45).
  final int revision;
  final DateTime? publishedAt;
  final DateTime? closedAt;

  String get priceText => content.transactionType == TransactionType.forRent
      ? Formatters.monthlyRent(content.price)
      : Formatters.money(content.price);

  String get place => '${content.districtName}, ${content.cityName}';

  /// `145 m² · 3+1 · Satılık Daire`
  String get summary => [
    Formatters.area(content.areaM2),
    if (content.roomLayout case final layout?) RoomLayouts.label(layout),
    '${content.transactionType.label} ${content.propertyType.label}',
  ].join(' · ');
}
