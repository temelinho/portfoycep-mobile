import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/app_user.dart';
import '../models/appointment.dart';
import '../models/customer.dart';
import '../models/offer.dart';
import '../repositories/appointment_repository.dart';
import '../repositories/customer_repository.dart';
import '../repositories/offer_repository.dart';
import '../services/connectivity_service.dart';
import 'record_changes.dart';
import 'single_operation.dart';

@immutable
class CustomerPage {
  const CustomerPage({
    required this.customer,
    required this.notes,
    this.appointments = const [],
    this.offers = const [],
  });

  final Customer customer;
  final List<CustomerNote> notes;

  /// Empty when the customer does not use the app.
  final List<Appointment> appointments;
  final List<Offer> offers;
}

/// One customer with the notes, appointments and offers (SCR-17).
class CustomerDetailProvider extends ChangeNotifier with SingleOperation {
  CustomerDetailProvider({
    required this._customers,
    required this._appointments,
    required this._offers,
    required this._connectivity,
    required RecordChanges changes,
    required this._user,
    required this._id,
  }) {
    unawaited(reload());
    _subscription = changes
        .of({RecordKind.customer, RecordKind.appointment, RecordKind.offer})
        .listen((_) => unawaited(_load()));
  }

  final CustomerRepository _customers;
  final AppointmentRepository _appointments;
  final OfferRepository _offers;
  final ConnectivityService _connectivity;
  final AppUser _user;
  final String _id;
  late final StreamSubscription<void> _subscription;

  /// The same for every try, so that a note is added once (AR-21).
  late String _noteId = _customers.newNoteId(_id);

  ViewState<CustomerPage> _state = const ViewLoading();
  ViewState<CustomerPage> get state => _state;

  /// The office owner only reads.
  bool manages(Customer customer) => customer.agentId == _user.id;

  Future<void> reload() async {
    _state = const ViewLoading();
    notify();
    await _load();
  }

  Future<void> _load() async {
    try {
      final customer = await _customers.read(_id);
      final notes = _customers.notes(_id);
      final usesApp = customer.userId != null;
      final appointments = usesApp ? _appointments.ofCustomer(customer) : null;
      final offers = usesApp ? _offers.ofCustomer(customer) : null;
      await Future.wait([notes, ?appointments, ?offers]);
      _state = ViewData(
        CustomerPage(
          customer: customer,
          notes: await notes,
          appointments: await appointments ?? const [],
          offers: await offers ?? const [],
        ),
      );
    } on AppException catch (error) {
      _state = ViewError(error);
    }
    notify();
  }

  Future<void> addNote(String text) => _run(() async {
    await _customers.addNote(
      _id,
      noteId: _noteId,
      text: text,
      createdBy: _user.id,
    );
    _noteId = _customers.newNoteId(_id);
  });

  Future<void> deleteNote(CustomerNote note) =>
      _run(() => _customers.deleteNote(_id, note.id));

  Future<void> _run(Future<void> Function() action) => runOnce(() async {
    await _connectivity.ensureOnline();
    await action();
    await _load();
  });

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
