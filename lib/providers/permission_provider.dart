import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/permission.dart';
import '../models/user_role.dart';
import '../repositories/role_repository.dart';
import 'session_state.dart';

/// What the signed-in user may do (K12). This only decides which buttons are
/// shown; Security Rules check every request.
class PermissionProvider extends ChangeNotifier {
  PermissionProvider(this._roles);

  final RoleRepository _roles;

  UserRole? _role;
  bool _isCustomer = false;
  bool _isDisposed = false;

  ViewState<Set<Permission>> _state = const ViewLoading();
  ViewState<Set<Permission>> get state => _state;

  /// False until the permissions are known.
  bool can(Permission permission) => switch (_state) {
    ViewData(:final value) =>
      value.contains(permission) &&
          (_isCustomer || !Permission.ofCustomers.contains(permission)),
    _ => false,
  };

  /// Reads the permissions again when the role changes.
  void follow(SessionState session) {
    final user = session is SessionSignedIn ? session.user : null;
    final role = user?.role;
    _isCustomer = user?.isCustomer ?? false;
    if (role == _role) return;
    _role = role;
    unawaited(retry());
  }

  Future<void> retry() async {
    final role = _role;
    _set(const ViewLoading());
    if (role == null) return;

    ViewState<Set<Permission>> result;
    try {
      result = ViewData(await _roles.permissionsOf(role));
    } on AppException catch (error) {
      result = ViewError(error);
    }
    // The role may have changed while waiting.
    if (role == _role) _set(result);
  }

  void _set(ViewState<Set<Permission>> state) {
    if (_isDisposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
