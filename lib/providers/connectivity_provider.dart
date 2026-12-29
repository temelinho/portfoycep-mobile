import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/connectivity_service.dart';

/// Lets screens warn about a missing connection and close their buttons
/// (NFR-05).
class ConnectivityProvider extends ChangeNotifier {
  ConnectivityProvider(ConnectivityService connectivity) {
    _changes = connectivity.onlineChanges.listen(_update);
    unawaited(connectivity.isOnline().then(_update, onError: (Object _) {}));
  }

  late final StreamSubscription<bool> _changes;
  bool _isDisposed = false;

  /// True until the device says otherwise.
  bool _isOnline = true;
  bool get isOnline => _isOnline;

  void _update(bool isOnline) {
    if (_isDisposed || _isOnline == isOnline) return;
    _isOnline = isOnline;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_changes.cancel());
    super.dispose();
  }
}
