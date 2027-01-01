import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../core/utils/appointment_times.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/property.dart';
import '../repositories/appointment_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/property_repository.dart';
import '../services/connectivity_service.dart';
import 'record_changes.dart';
import 'single_operation.dart';

@immutable
class AppointmentOptions {
  const AppointmentOptions({
    required this.property,
    required this.days,
    required this._taken,
    required this._now,
  });

  final Property property;
  final List<DateTime> days;
  final Set<DateTime> _taken;
  final DateTime _now;

  bool isOpen(DateTime start) =>
      AppointmentTimes.isOpen(start, _now) && !_taken.contains(start);
}

/// Day and hour of a new appointment (SCR-13).
class AppointmentFormProvider extends ChangeNotifier with SingleOperation {
  AppointmentFormProvider({
    required this._appointments,
    required this._properties,
    required this._notifications,
    required this._connectivity,
    required this._changes,
    required this._customer,
    required this._propertyId,
  }) {
    unawaited(reload());
  }

  final AppointmentRepository _appointments;
  final PropertyRepository _properties;
  final NotificationRepository _notifications;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final AppUser _customer;
  final String _propertyId;

  ViewState<AppointmentOptions> _state = const ViewLoading();
  ViewState<AppointmentOptions> get state => _state;

  DateTime? _day;
  DateTime? get day => _day;

  DateTime? _start;
  DateTime? get start => _start;

  Future<void> reload() async {
    _state = const ViewLoading();
    notify();
    try {
      final now = DateTime.now();
      final property = await _properties.read(_propertyId);
      final options = AppointmentOptions(
        property: property,
        days: AppointmentTimes.days(now),
        taken: await _appointments.takenTimes(property.agentId, now),
        now: now,
      );
      // The first day with a free hour.
      _day ??= options.days.firstWhere(
        (day) => AppointmentTimes.startsOf(day).any(options.isOpen),
        orElse: () => options.days.first,
      );
      _state = ViewData(options);
    } on AppException catch (error) {
      _state = ViewError(error);
    }
    notify();
  }

  void selectDay(DateTime day) {
    _day = day;
    _start = null;
    notify();
  }

  void selectStart(DateTime start) {
    _start = start;
    notify();
  }

  String? _id;

  /// Returns the id of the new appointment.
  Future<String> submit(Property property) async {
    final id = _id ??= _appointments.newId();
    await runOnce(() async {
      await _connectivity.ensureOnline();
      await _appointments.request(
        id: id,
        property: property,
        customer: _customer,
        startAt: _start!,
      );
      _changes.report(RecordKind.appointment);
      unawaited(
        _notifications.send(
          NewNotification(
            type: NotificationType.appointmentRequested,
            sourceId: id,
            recipientId: property.agentId,
            actorId: _customer.id,
            subject: property.content.title,
            startAt: _start,
          ),
        ),
      );
    });
    return id;
  }
}
