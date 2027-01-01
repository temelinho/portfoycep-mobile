import '../core/errors/app_exception.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/appointment.dart';
import '../models/property.dart';
import '../models/record_scope.dart';
import '../models/user_role.dart';
import '../repositories/appointment_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/offer_repository.dart';
import 'offer_messages.dart';

typedef OpenDealCounts = ({int offers, int appointments});

/// What happens to the appointments and offers when a property is closed or
/// given to another agent (BR-12, BR-13, BR-15, K52).
class PropertyDeals {
  const PropertyDeals({
    required this._appointments,
    required this._offers,
    required this._notifications,
  });

  final AppointmentRepository _appointments;
  final OfferRepository _offers;
  final NotificationRepository _notifications;

  /// Shown before the property is closed.
  Future<OpenDealCounts> countOpen(Property property, AppUser actor) async {
    final scope = RecordScope.of(actor);
    final (offers, appointments) = (
      _offers.openOf(property, scope),
      _appointments.openOf(property, scope),
    );
    await Future.wait([offers, appointments]);
    return (
      offers: (await offers).length,
      appointments: (await appointments).length,
    );
  }

  /// Stops a transfer to an agent who is busy at one of the visits.
  Future<void> ensureTransferable(
    Property property, {
    required String agentId,
    required AppUser actor,
  }) async => _appointments.ensureFree(
    agentId,
    await _appointments.openOf(property, RecordScope.of(actor)),
  );

  /// Brings the open records in line with [property], one by one. Safe to
  /// repeat: what an interrupted run left is done by the next one.
  Future<void> settle(Property property, AppUser actor) async {
    final isClosed = !property.status.isOpen;
    // An open property changes only its agent, which an office owner does.
    if (!isClosed && actor.role != UserRole.officeOwner) return;
    final scope = RecordScope.of(actor);
    try {
      for (final offer in await _offers.openOf(property, scope)) {
        if (!isClosed) {
          await _offers.moveTo(offer, property.agentId);
        } else if (await _offers.closeWithProperty(offer)) {
          await sendOfferNotifications(
            _notifications,
            await _offers.read(offer.id),
            actorId: actor.id,
          );
        }
      }
      for (final appointment in await _appointments.openOf(property, scope)) {
        if (isClosed) {
          await _cancel(appointment, actor);
        } else {
          await _appointments.moveTo(appointment, property.agentId);
        }
      }
    } on AppException {
      // The property itself is saved. The next visit to its page goes on.
    }
  }

  Future<void> _cancel(Appointment appointment, AppUser actor) async {
    await _appointments.cancel(appointment, Appointment.propertyClosed, actor);
    final customerId = appointment.customerId;
    if (customerId == null) return;
    await _notifications.send(
      NewNotification(
        type: NotificationType.appointmentCancelled,
        sourceId: appointment.id,
        recipientId: customerId,
        actorId: actor.id,
        subject: appointment.propertyTitle,
        startAt: appointment.startAt,
      ),
    );
  }
}
