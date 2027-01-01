import '../core/errors/app_exception.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/appointment.dart';
import '../models/property.dart';
import '../models/record_scope.dart';
import '../models/user_role.dart';
import '../repositories/appointment_repository.dart';
import '../repositories/notification_repository.dart';

/// What happens to the appointments when a property is closed or given to
/// another agent (BR-13, BR-15, K52).
class PropertyDeals {
  const PropertyDeals({
    required this._appointments,
    required this._notifications,
  });

  final AppointmentRepository _appointments;
  final NotificationRepository _notifications;

  /// Stops a transfer to an agent who is busy at one of the visits.
  Future<void> ensureTransferable(
    Property property, {
    required String agentId,
    required AppUser actor,
  }) async => _appointments.ensureFree(
    agentId,
    await _appointments.openOf(property, RecordScope.of(actor)),
  );

  /// Brings the open appointments in line with [property], one by one. Safe to
  /// repeat: what an interrupted run left is done by the next one.
  Future<void> settle(Property property, AppUser actor) async {
    final isClosed = !property.status.isOpen;
    // An open property changes only its agent, which an office owner does.
    if (!isClosed && actor.role != UserRole.officeOwner) return;
    try {
      final open = await _appointments.openOf(property, RecordScope.of(actor));
      for (final appointment in open) {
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
