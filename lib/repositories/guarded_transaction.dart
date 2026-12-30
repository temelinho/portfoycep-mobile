import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/errors/error_mapper.dart';

extension GuardedTransaction on FirebaseFirestore {
  /// Runs a write that reaches the server or fails. It is never queued while
  /// there is no connection (AR-20).
  Future<void> guardedTransaction(
    Future<void> Function(Transaction transaction) action,
  ) =>
      guard(() => runTransaction(action, timeout: const Duration(seconds: 15)));
}
