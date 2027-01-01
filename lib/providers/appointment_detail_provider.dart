import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/agent.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/appointment.dart';
import '../models/user_role.dart';
import '../repositories/agent_repository.dart';
import '../repositories/appointment_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/property_repository.dart';
import '../services/connectivity_service.dart';
import 'record_changes.dart';
import 'single_operation.dart';

@immutable
class AppointmentPage {
  const AppointmentPage({
    required this.appointment,
    required this.agent,
    required this.isPropertyVisible,
    this.contact,
    this.note,
  });

  final Appointment appointment;
  final Agent agent;

  /// False for example for a customer after the property was sold.
  final bool isPropertyVisible;

  /// Only for the office; the property owner may not see it (FR-APT-07).
  final CustomerContact? contact;

  /// Only for the office.
  final String? note;
}

/// One appointment and the decisions about it (SCR-12).
class AppointmentDetailProvider extends ChangeNotifier with SingleOperation {
  AppointmentDetailProvider({
    required this._appointments,
    required this._agents,
    required this._properties,
    required this._notifications,
    required this._connectivity,
    required this._changes,
    required this._user,
    required this._id,
  }) {
    unawaited(reload());
  }

  final AppointmentRepository _appointments;
  final AgentRepository _agents;
  final PropertyRepository _properties;
  final NotificationRepository _notifications;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final AppUser _user;
  final String _id;

  ViewState<AppointmentPage> _state = const ViewLoading();
  ViewState<AppointmentPage> get state => _state;

  bool isCustomerOf(Appointment appointment) =>
      appointment.customerId == _user.id;

  bool isAgentOf(Appointment appointment) =>
      _user.role == UserRole.agent && appointment.agentId == _user.id;

  Future<void> reload() async {
    _state = const ViewLoading();
    notify();
    await _load();
  }

  Future<void> _load() async {
    try {
      final appointment = await _appointments.read(_id);
      final isOffice = appointment.officeId == _user.officeId;
      final agent = _agents.read(appointment.agentId);
      final property = _properties.readIfVisible(appointment.propertyId);
      final contact = isOffice ? _appointments.readContact(_id) : null;
      final note = isOffice && appointment.status == AppointmentStatus.completed
          ? _appointments.readNote(_id)
          : null;
      await Future.wait([agent, property, ?contact, ?note]);
      _state = ViewData(
        AppointmentPage(
          appointment: appointment,
          agent: await agent,
          isPropertyVisible: await property != null,
          contact: await contact,
          note: await note,
        ),
      );
    } on AppException catch (error) {
      _state = ViewError(error);
    }
    notify();
  }

  Future<void> approve(Appointment appointment) => _decide(
    appointment,
    () => _appointments.approve(appointment),
    NotificationType.appointmentApproved,
  );

  Future<void> reject(Appointment appointment, String reason) => _decide(
    appointment,
    () => _appointments.reject(appointment, reason, _user),
    NotificationType.appointmentRejected,
  );

  Future<void> cancel(Appointment appointment, String reason) => _decide(
    appointment,
    () => _appointments.cancel(appointment, reason, _user),
    NotificationType.appointmentCancelled,
  );

  Future<void> complete(Appointment appointment, String? note) =>
      _decide(appointment, () => _appointments.complete(appointment, note));

  Future<void> _decide(
    Appointment appointment,
    Future<void> Function() action, [
    NotificationType? type,
  ]) => runOnce(() async {
    await _connectivity.ensureOnline();
    try {
      await action();
      _changes.report(RecordKind.appointment);
    } finally {
      // Also after an error: the other side may have changed it.
      await _load();
    }
    final recipientId = isCustomerOf(appointment)
        ? appointment.agentId
        : appointment.customerId;
    if (type == null || recipientId == null) return;
    unawaited(
      _notifications.send(
        NewNotification(
          type: type,
          sourceId: appointment.id,
          recipientId: recipientId,
          actorId: _user.id,
          subject: appointment.propertyTitle,
          startAt: appointment.startAt,
        ),
      ),
    );
  });
}
