import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import 'app_user.dart';
import 'user_role.dart';

enum NotificationSource {
  appointment('appointment'),
  offer('offer'),
  property('property'),
  invitation('invitation');

  const NotificationSource(this.id);

  final String id;
}

/// Events of docs/02-functional-requirements.md, section 7. The app writes
/// the text from the type and the parameters (K13).
enum NotificationType {
  appointmentRequested(
    'appointment_requested',
    NotificationSource.appointment,
    'Yeni randevu talebi',
  ),
  appointmentApproved(
    'appointment_approved',
    NotificationSource.appointment,
    'Randevunuz onaylandı',
  ),
  appointmentRejected(
    'appointment_rejected',
    NotificationSource.appointment,
    'Randevu talebiniz reddedildi',
  ),
  appointmentCancelled(
    'appointment_cancelled',
    NotificationSource.appointment,
    'Randevu iptal edildi',
  ),
  offerReceived('offer_received', NotificationSource.offer, 'Yeni teklif'),
  offerApproved(
    'offer_approved',
    NotificationSource.offer,
    'Karşı teklif onaylandı',
  ),
  offerCountered(
    'offer_countered',
    NotificationSource.offer,
    'Karşı teklif verildi',
  ),
  offerAccepted(
    'offer_accepted',
    NotificationSource.offer,
    'Teklif kabul edildi',
  ),
  offerRejected(
    'offer_rejected',
    NotificationSource.offer,
    'Teklif reddedildi',
  ),
  invitationAccepted(
    'invitation_accepted',
    NotificationSource.invitation,
    'Davetiniz kabul edildi',
  ),
  invitationRejected(
    'invitation_rejected',
    NotificationSource.invitation,
    'Davetiniz reddedildi',
  ),
  requestMatched(
    'request_matched',
    NotificationSource.property,
    'Talebinize uyan ilan',
  ),
  propertyTransferred(
    'property_transferred',
    NotificationSource.property,
    'Size bir ilan devredildi',
  );

  const NotificationType(this.id, this.source, this.title);

  final String id;
  final NotificationSource source;
  final String title;

  static NotificationType? tryParse(Object? id) =>
      values.where((type) => type.id == id).firstOrNull;
}

/// A notification that is about to be written.
@immutable
class NewNotification {
  const NewNotification({
    required this.type,
    required this.sourceId,
    required this.recipientId,
    required this.actorId,
    required this.subject,
    this.startAt,
    this.amount,
    this.event = '',
  });

  final NotificationType type;
  final String sourceId;

  /// A user, or an `owners` or `offices` record (K56).
  final String recipientId;
  final String actorId;

  /// Title of the property or name of the person.
  final String subject;
  final DateTime? startAt;

  /// The latest amount of an offer.
  final int? amount;

  /// Tells apart events of the same type on the same record.
  final String event;

  /// The same event has the same id, so it is written once.
  String get id => '${sourceId}_${type.id}${event}_$recipientId';
}

/// A `notifications` document.
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.sourceId,
    required this.subject,
    required this.isRead,
    required this.createdAt,
    this.startAt,
    this.amount,
  });

  factory AppNotification.fromMap(String id, Map<String, dynamic> data) {
    final type = NotificationType.tryParse(data['type']);
    if (data
        case {
          'sourceId': final String sourceId,
          'params': {
            'subject': final String subject,
            'startAt': final Timestamp? startAt,
            'amount': final int? amount,
          },
          'isRead': final bool isRead,
          'createdAt': final Timestamp createdAt,
        }
        when type != null) {
      return AppNotification(
        id: id,
        type: type,
        sourceId: sourceId,
        subject: subject,
        startAt: startAt?.toDate(),
        amount: amount,
        isRead: isRead,
        createdAt: createdAt.toDate(),
      );
    }
    throw AppException(
      AppErrorKind.unknown,
      code: 'invalid-notification-document',
    );
  }

  final String id;
  final NotificationType type;
  final String sourceId;
  final String subject;
  final DateTime? startAt;
  final int? amount;
  final bool isRead;
  final DateTime createdAt;
}

/// Ids whose notifications the user reads.
List<String> recipientIdsOf(AppUser user) => [
  user.id,
  ...user.ownerIds,
  if (user.role == UserRole.officeOwner) ?user.officeId,
];
