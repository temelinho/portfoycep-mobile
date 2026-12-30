import 'dart:async';

import 'package:flutter/foundation.dart';

/// Runs one write at a time and tells the screen while it runs (AR-09).
mixin SingleOperation on ChangeNotifier {
  Future<void>? _running;
  bool _isDisposed = false;

  bool get isBusy => _running != null;

  /// A second call while an operation runs gets the running one.
  @protected
  Future<void> runOnce(Future<void> Function() action) {
    if (_running case final running?) return running;
    final running = Future(action).whenComplete(() {
      _running = null;
      notify();
    });
    _running = running;
    notify();
    return running;
  }

  /// Does nothing after the page closed.
  @protected
  void notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
