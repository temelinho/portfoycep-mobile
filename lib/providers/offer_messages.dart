import '../models/app_notification.dart';
import '../models/offer.dart';
import '../repositories/notification_repository.dart';

/// Tells the other parties what happened to [offer], as it was saved. A
/// withdrawn offer is not announced (docs/02, section 7).
Future<void> sendOfferNotifications(
  NotificationRepository notifications,
  Offer offer, {
  required String actorId,
  bool isCounterApproved = false,
}) async {
  final type = switch (offer.status) {
    OfferStatus.pending when isCounterApproved =>
      NotificationType.offerApproved,
    OfferStatus.pending => NotificationType.offerReceived,
    OfferStatus.countered => NotificationType.offerCountered,
    OfferStatus.accepted => NotificationType.offerAccepted,
    OfferStatus.rejected => NotificationType.offerRejected,
    OfferStatus.withdrawn => null,
  };
  if (type == null) return;
  final other = offer.status == OfferStatus.pending
      ? offer.agentId
      : offer.customerId;
  await Future.wait([
    for (final recipientId in [other, offer.ownerId])
      notifications.send(
        NewNotification(
          type: type,
          sourceId: offer.id,
          recipientId: recipientId,
          actorId: actorId,
          subject: offer.propertyTitle,
          amount: offer.amount,
          event: '${offer.eventCount}',
        ),
      ),
  ]);
}
