import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/errors/error_mapper.dart';

/// Deletes the Firestore data that is stored on the device (K20).
class LocalCacheRepository {
  LocalCacheRepository(this._firestore, {this.isStoredOnDisk = !kIsWeb});

  final FirebaseFirestore _firestore;

  /// False on the web: data stays in memory there, and a closed Firestore
  /// cannot be used again before the page is reloaded.
  final bool isStoredOnDisk;

  /// [isInUse] tells whether Firestore was used since the app started. It has
  /// to be closed first in that case; the next request opens it again.
  Future<void> clear({required bool isInUse}) async {
    if (!isStoredOnDisk) return;
    await guard(() async {
      if (isInUse) await _firestore.terminate();
      await _firestore.clearPersistence();
    });
  }
}
