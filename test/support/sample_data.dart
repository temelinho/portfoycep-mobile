import 'package:portfoycep/models/city.dart';
import 'package:portfoycep/models/invitation.dart';
import 'package:portfoycep/models/office.dart';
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
