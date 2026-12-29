import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../services/connectivity_service.dart';

/// Sends the verification e-mail again and checks the result (FR-AUTH-06).
/// The waiting time is the same on every screen.
class EmailVerificationProvider extends ChangeNotifier {
  EmailVerificationProvider({
    required this._auth,
    required this._connectivity,
    this._now = DateTime.now,
  });

  static const _waitSeconds = 60;

  final AuthService _auth;
  final ConnectivityService _connectivity;
  final DateTime Function() _now;

  Timer? _ticker;
  bool _isBusy = false;
  bool get isBusy => _isBusy;

  int _secondsLeft = 0;

  /// Zero when the e-mail can be sent again.
  int get secondsLeft => _secondsLeft;

  /// Reads when the last e-mail was sent. Registration sends the first one.
  void syncWait() {
    final sentAt = _auth.verificationSentAt;
    final passed = sentAt == null
        ? _waitSeconds
        : _now().difference(sentAt).inSeconds;
    final left = (_waitSeconds - passed).clamp(0, _waitSeconds);

    if (left == 0) {
      _ticker?.cancel();
      _ticker = null;
    } else {
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => syncWait());
    }
    if (left == _secondsLeft) return;
    _secondsLeft = left;
    notifyListeners();
  }

  /// Returns false when nothing was sent, because the wait is not over.
  Future<bool> resend() => _run(() async {
    syncWait();
    if (_secondsLeft > 0) return false;
    await _connectivity.ensureOnline();
    await _auth.sendVerificationEmail();
    syncWait();
    return true;
  });

  /// Returns whether the address is verified now. The session follows the
  /// refreshed account by itself.
  Future<bool> check() => _run(() async {
    await _connectivity.ensureOnline();
    return (await _auth.refreshAccount()).emailVerified;
  });

  Future<bool> _run(Future<bool> Function() action) async {
    if (_isBusy) return false;
    _isBusy = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _isBusy = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    _ticker?.cancel();
    super.dispose();
  }
}
