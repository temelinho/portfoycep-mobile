import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';
import '../services/connectivity_service.dart';

/// Saves the profile of the signed-in user (FR-AUTH-08). The session reads
/// the new values from the user document.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({required this._connectivity, required this._users});

  final ConnectivityService _connectivity;
  final UserRepository _users;

  Future<void>? _saving;
  bool _isDisposed = false;

  bool get isBusy => _saving != null;

  /// A second call while saving gets the running one (AR-09).
  Future<void> save(AppUser user) {
    if (_saving case final running?) return running;
    final saving = _save(user).whenComplete(() {
      _saving = null;
      if (!_isDisposed) notifyListeners();
    });
    _saving = saving;
    notifyListeners();
    return saving;
  }

  Future<void> _save(AppUser user) async {
    await _connectivity.ensureOnline();
    await _users.updateProfile(user);
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
