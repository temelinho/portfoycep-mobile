import 'dart:async';

import '../core/state/result_page.dart';
import '../models/appointment.dart';
import '../models/record_scope.dart';
import '../repositories/appointment_repository.dart';
import 'paged_list.dart';
import 'record_changes.dart';

/// Appointments of the signed-in user (SCR-11).
class AppointmentsProvider extends PagedList<Appointment> {
  AppointmentsProvider({
    required AppointmentRepository appointments,
    required RecordChanges changes,
    required RecordScope scope,
  }) : this._(appointments, changes, scope, _Selection());

  AppointmentsProvider._(
    AppointmentRepository appointments,
    RecordChanges changes,
    RecordScope scope,
    this._selection,
  ) : super(
        (after) => _selection.isPast
            ? appointments.past(scope, after: after)
            : appointments.upcoming(scope, after: after),
        changes: changes.of({RecordKind.appointment, RecordKind.property}),
      );

  final _Selection _selection;

  bool get isPast => _selection.isPast;

  void show({required bool isPast}) {
    if (isPast == _selection.isPast) return;
    _selection.isPast = isPast;
    unawaited(reload());
  }
}

/// Read by the list each time it starts over.
class _Selection {
  bool isPast = false;
}

/// The next three appointments on the home page.
class NextAppointmentsProvider extends PagedList<Appointment> {
  NextAppointmentsProvider({
    required AppointmentRepository appointments,
    required RecordChanges changes,
    required RecordScope scope,
  }) : super(
         (_) async => ResultPage(
           (await appointments.upcoming(scope)).items.take(3).toList(),
         ),
         changes: changes.of({
           RecordKind.appointment,
           RecordKind.property,
           RecordKind.home,
         }),
       );
}
