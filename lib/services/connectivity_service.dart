import 'package:connectivity_plus/connectivity_plus.dart';

import '../core/errors/app_exception.dart';

/// Tells whether the device has a network. The network itself may still have
/// no internet access, so requests must handle connection errors too.
class ConnectivityService {
  ConnectivityService(this._connectivity);

  final Connectivity _connectivity;

  Stream<bool> get onlineChanges =>
      _connectivity.onConnectivityChanged.map(_hasNetwork).distinct();

  Future<bool> isOnline() async =>
      _hasNetwork(await _connectivity.checkConnectivity());

  /// Called before every write (AR-20).
  Future<void> ensureOnline() async {
    if (!await isOnline()) throw AppException(AppErrorKind.network);
  }

  static bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
