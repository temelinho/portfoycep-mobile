import 'package:portfoycep/models/appointment.dart';
import 'package:portfoycep/models/agent.dart';
import 'package:portfoycep/models/city.dart';
import 'package:portfoycep/models/customer.dart';
import 'package:portfoycep/models/customer_request.dart';
import 'package:portfoycep/models/invitation.dart';
import 'package:portfoycep/models/offer.dart';
import 'package:portfoycep/models/office.dart';
import 'package:portfoycep/models/owner.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/property_details.dart';
import 'package:portfoycep/models/property_feature.dart';
import 'package:portfoycep/models/user_role.dart';

const cities = [
  City(
    id: '34',
    name: 'İstanbul',
    districts: [District(id: '34-kadikoy', name: 'Kadıköy')],
  ),
  City(
    id: '44',
    name: 'Malatya',
    districts: [
      District(id: '44-battalgazi', name: 'Battalgazi'),
      District(id: '44-yesilyurt', name: 'Yeşilyurt'),
    ],
  ),
];

const yilmazEmlak = Office(
  id: 'o1',
  name: 'Yılmaz Emlak',
  phone: '04221234567',
  address: 'İnönü Caddesi No: 1',
  cityId: '44',
  districtId: '44-battalgazi',
  ownerId: 'u1',
);

/// Sent on 22 December 2026 at 14.00 in Turkey.
Invitation invitationOf(
  String id, {
  UserRole role = UserRole.agent,
  InvitationStatus status = InvitationStatus.pending,
  String email = 'ali@example.com',
  String officeName = 'Yılmaz Emlak',
}) => Invitation(
  id: id,
  officeId: 'o1',
  officeName: officeName,
  email: email,
  role: role,
  status: status,
  ownerId: role == UserRole.propertyOwner ? 'w1' : null,
  createdAt: DateTime.utc(2026, 12, 22, 11),
);

/// Joined on 22 December 2026.
Agent agentOf(
  String id, {
  String fullName = 'Ali Demir',
  AgentStatus status = AgentStatus.active,
  int openPropertyCount = 0,
}) => Agent(
  id: id,
  officeId: 'o1',
  officeName: 'Yılmaz Emlak',
  fullName: fullName,
  phone: '05321234567',
  status: status,
  openPropertyCount: openPropertyCount,
  joinedAt: DateTime.utc(2026, 12, 22, 11),
);

Owner ownerOf(String id, {String fullName = 'Hasan Kaya', String? userId}) =>
    Owner(
      id: id,
      officeId: 'o1',
      createdBy: 'u1',
      fullName: fullName,
      phone: '05331234567',
      userId: userId,
    );

PropertyContent contentOf({
  String title = 'Merkezde 3+1 daire',
  int price = 4250000,
  String ownerId = 'w1',
  TransactionType transactionType = TransactionType.forSale,
  PropertyType propertyType = PropertyType.apartment,
}) => PropertyContent(
  ownerId: ownerId,
  transactionType: transactionType,
  propertyType: propertyType,
  title: title,
  description: 'Çarşıya yakın, geniş ve aydınlık daire.',
  price: price,
  cityId: '44',
  cityName: 'Malatya',
  districtId: '44-battalgazi',
  districtName: 'Battalgazi',
  areaM2: 145,
  roomLayout: propertyType.hasRooms ? '3+1' : null,
  featureIds: const ['elevator'],
);

/// Of the agent `u1` in the office `o1`.
Property propertyOf(
  String id, {
  PropertyStatus status = PropertyStatus.published,
  PropertyContent? content,
  String officeId = 'o1',
  String agentId = 'u1',
  int? imageCount,
  int revision = 1,
}) => Property(
  id: id,
  officeId: officeId,
  agentId: agentId,
  status: status,
  content: content ?? contentOf(),
  imageCount: imageCount ?? (status == PropertyStatus.draft ? 0 : 1),
  revision: revision,
  publishedAt: status == PropertyStatus.draft
      ? null
      : DateTime.utc(2026, 12, 22, 11),
);

const detailsOfProperty = PropertyDetails(
  address: 'Niyazi Mahallesi No: 5',
  ownerName: 'Hasan Kaya',
  ownerPhone: '05331234567',
);

const features = [
  PropertyFeature(
    id: 'balcony',
    name: 'Balkon',
    category: FeatureCategory.interior,
    order: 0,
  ),
  PropertyFeature(
    id: 'elevator',
    name: 'Asansör',
    category: FeatureCategory.building,
    order: 1,
  ),
];

/// A visit of the customer `m1` in three days at 14.00.
Appointment appointmentOf(
  String id, {
  AppointmentStatus status = AppointmentStatus.pending,
  String agentId = 'u1',
  String? customerId = 'm1',
  int days = 3,
  String? closeReason,
}) {
  final now = DateTime.now().toUtc();
  return Appointment(
    id: id,
    propertyId: '10000001',
    propertyTitle: 'Merkezde 3+1 daire',
    officeId: 'o1',
    agentId: agentId,
    ownerId: 'w1',
    customerId: customerId,
    startAt: DateTime.utc(now.year, now.month, now.day + days, 11),
    status: status,
    closeReason: closeReason,
  );
}

/// Offer of the customer `m1` for 3.900.000 TL.
Offer offerOf({
  OfferStatus status = OfferStatus.pending,
  String agentId = 'u1',
  String customerId = 'm1',
  int amount = 3900000,
  int eventCount = 1,
  String? closeReason,
}) => Offer(
  id: Offer.idOf('10000001', customerId),
  propertyId: '10000001',
  propertyTitle: 'Merkezde 3+1 daire',
  listPrice: 4250000,
  officeId: 'o1',
  agentId: agentId,
  ownerId: 'w1',
  customerId: customerId,
  status: status,
  amount: amount,
  eventCount: eventCount,
  closeReason: closeReason,
  updatedAt: DateTime.utc(2026, 12, 22, 11),
);

Customer customerOf(
  String id, {
  String fullName = 'Can Er',
  String agentId = 'u1',
  String? userId,
}) => Customer(
  id: id,
  officeId: 'o1',
  agentId: agentId,
  fullName: fullName,
  phone: '05351234567',
  userId: userId,
);

/// A flat for sale with three bedrooms in Malatya, like [contentOf].
RequestContent requestContentOf({
  int minPrice = 3000000,
  int maxPrice = 5000000,
  int minBedrooms = 3,
  String? districtId,
}) => RequestContent(
  transactionType: TransactionType.forSale,
  propertyType: PropertyType.apartment,
  cityId: '44',
  cityName: 'Malatya',
  districtId: districtId,
  districtName: districtId == null ? null : 'Yeşilyurt',
  minPrice: minPrice,
  maxPrice: maxPrice,
  minBedrooms: minBedrooms,
);

CustomerRequest requestOf(
  String id, {
  RequestStatus status = RequestStatus.active,
  RequestContent? content,
}) => CustomerRequest(
  id: id,
  customerId: id.split('_').first,
  status: status,
  content: content ?? requestContentOf(),
  createdAt: DateTime.utc(2026, 12, 22, 11),
);
