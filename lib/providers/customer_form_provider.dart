import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/customer.dart';
import '../repositories/customer_repository.dart';
import '../services/connectivity_service.dart';
import 'record_changes.dart';
import 'single_operation.dart';

/// Adds or changes one customer record (FR-CRM-01).
class CustomerFormProvider extends ChangeNotifier with SingleOperation {
  CustomerFormProvider({
    required this._customers,
    required this._connectivity,
    required this._changes,
  });

  final CustomerRepository _customers;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;

  late final _newId = _customers.newId();

  Future<void> save(
    AppUser agent, {
    required Customer? current,
    required String fullName,
    required String phone,
    required String? email,
  }) => runOnce(() async {
    await _connectivity.ensureOnline();
    final customer = Customer(
      id: current?.id ?? _newId,
      officeId: current?.officeId ?? agent.officeId!,
      agentId: current?.agentId ?? agent.id,
      userId: current?.userId,
      fullName: fullName,
      phone: phone,
      email: email,
    );
    current == null
        ? await _customers.add(customer)
        : await _customers.update(customer);
    _changes.report(RecordKind.customer);
  });
}
