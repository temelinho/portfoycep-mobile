import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

enum AppointmentStatus {
  pending('pending', 'Beklemede'),
  approved('approved', 'Onaylandı'),
  rejected('rejected', 'Reddedildi'),
  cancelled('cancelled', 'İptal edildi'),
  completed('completed', 'Tamamlandı');

  const AppointmentStatus(this.id, this.label);

  final String id;
  final String label;

  /// Can still take place.
  bool get isOpen => this == pending || this == approved;

  static AppointmentStatus? tryParse(Object? id) =>
      values.where((status) => status.id == id).firstOrNull;
}

/// An `appointments` document: a visit to a property.
@immutable
class Appointment {
  const Appointment({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.officeId,
    required this.agentId,
    required this.ownerId,
    required this.customerId,
    required this.startAt,
    required this.status,
    this.closeReason,
  });

  factory Appointment.fromMap(String id, Map<String, dynamic> data) {
    final status = AppointmentStatus.tryParse(data['status']);
    if (data
        case {
          'propertyId': final String propertyId,
          'propertyTitle': final String propertyTitle,
          'officeId': final String officeId,
          'agentId': final String agentId,
          'ownerId': final String ownerId,
          'customerId': final String? customerId,
          'startAt': final Timestamp startAt,
          'closeReason': final String? closeReason,
        }
        when status != null) {
      return Appointment(
        id: id,
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        officeId: officeId,
        agentId: agentId,
        ownerId: ownerId,
        customerId: customerId,
        startAt: startAt.toDate(),
        status: status,
        closeReason: closeReason,
      );
    }
    throw AppException(
      AppErrorKind.unknown,
      code: 'invalid-appointment-document',
    );
  }

  /// [closeReason] when the property was sold or rented (BR-13).
  static const propertyClosed = 'property_closed';

  final String id;
  final String propertyId;
  final String propertyTitle;
  final String officeId;
  final String agentId;

  /// The `owners` record of the property.
  final String ownerId;
  final String? customerId;
  final DateTime startAt;
  final AppointmentStatus status;
  final String? closeReason;

  bool isUpcomingAt(DateTime now) => status.isOpen && startAt.isAfter(now);

  /// K54: Nobody answered before the visit.
  bool isUnansweredAt(DateTime now) =>
      status == AppointmentStatus.pending && !startAt.isAfter(now);

  String? get reasonText =>
      closeReason == propertyClosed ? 'İlan kapandı.' : closeReason;
}

/// Name and phone of the customer, hidden from the property owner.
@immutable
class CustomerContact {
  const CustomerContact({required this.name, required this.phone});

  factory CustomerContact.fromMap(Map<String, dynamic> data) {
    if (data case {
      'customerName': final String name,
      'customerPhone': final String phone,
    }) {
      return CustomerContact(name: name, phone: phone);
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-contact-document');
  }

  final String name;
  final String phone;

  Map<String, Object?> toMap() => {
    'customerName': name,
    'customerPhone': phone,
  };
}
