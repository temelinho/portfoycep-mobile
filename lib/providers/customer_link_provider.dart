import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../models/appointment.dart' show CustomerContact;
import '../models/customer.dart';
import '../repositories/customer_repository.dart';
import '../services/connectivity_service.dart';
import 'record_changes.dart';
import 'single_operation.dart';

/// Adds the sender of an appointment or an offer to the customers of the
/// agent (FR-CRM-02, K61).
class CustomerLinkProvider extends ChangeNotifier with SingleOperation {
  CustomerLinkProvider({
    required this._customers,
    required this._connectivity,
    required this._changes,
    required this._agent,
    required this._userId,
  }) {
    unawaited(_load());
  }

  final CustomerRepository _customers;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final AppUser _agent;
  final String _userId;

  late final customerId = Customer.idOf(_agent.id, _userId);

  /// Null until it is known, and when it cannot be read.
  bool? get isAdded => _isAdded;
  bool? _isAdded;

  Future<void> _load() async {
    try {
      _isAdded = await _customers.find(customerId) != null;
    } on AppException {
      _isAdded = null;
    }
    notify();
  }

  Future<void> add(CustomerContact contact) => runOnce(() async {
    await _connectivity.ensureOnline();
    await _customers.add(
      Customer(
        id: customerId,
        officeId: _agent.officeId!,
        agentId: _agent.id,
        userId: _userId,
        fullName: contact.name,
        phone: contact.phone,
      ),
    );
    _isAdded = true;
    _changes.report(RecordKind.customer);
  });
}
