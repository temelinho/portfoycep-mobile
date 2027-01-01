import '../core/errors/app_exception.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/customer_request.dart';
import '../models/property.dart';
import '../repositories/notification_repository.dart';
import '../repositories/request_repository.dart';

/// Tells customers that a property they look for was published (AC-10, K65).
class MatchNotifier {
  const MatchNotifier({required this._requests, required this._notifications});

  final RequestRepository _requests;
  final NotificationRepository _notifications;

  /// The property is already published, so an error here is not shown.
  Future<void> tell(Property property, AppUser actor) async {
    final List<CustomerRequest> found;
    try {
      found = await _requests.matching(property.content);
    } on AppException {
      return;
    }
    // One message for a customer with several requests, always from the same
    // request, so that it is not repeated.
    found.sort((a, b) => a.id.compareTo(b.id));
    final firstOf = <String, CustomerRequest>{};
    for (final request in found) {
      firstOf.putIfAbsent(request.customerId, () => request);
    }
    await Future.wait([
      for (final request in firstOf.values)
        _notifications.send(
          NewNotification(
            type: NotificationType.requestMatched,
            sourceId: property.id,
            recipientId: request.customerId,
            actorId: actor.id,
            subject: property.content.title,
            event: request.number,
          ),
        ),
    ]);
  }
}
