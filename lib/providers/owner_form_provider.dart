import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/owner.dart';
import '../models/portfolio_scope.dart';
import '../repositories/owner_repository.dart';
import '../services/connectivity_service.dart';
import 'single_operation.dart';

/// Adds or changes one owner record (FR-PRP-07).
class OwnerFormProvider extends ChangeNotifier with SingleOperation {
  OwnerFormProvider({required this._owners, required this._connectivity});

  final OwnerRepository _owners;
  final ConnectivityService _connectivity;

  late final _newId = _owners.newId();

  /// The record after the last save.
  Owner? get saved => _saved;
  Owner? _saved;

  Future<void> save(
    AppUser user, {
    required Owner? current,
    required String fullName,
    required String phone,
  }) => runOnce(() async {
    await _connectivity.ensureOnline();
    final owner = Owner(
      id: current?.id ?? _newId,
      officeId: current?.officeId ?? user.officeId!,
      createdBy: current?.createdBy ?? user.id,
      fullName: fullName,
      phone: phone,
      userId: current?.userId,
    );
    current == null
        ? await _owners.add(owner)
        : await _owners.update(owner, scope: PortfolioScope.of(user));
    _saved = owner;
  });
}
