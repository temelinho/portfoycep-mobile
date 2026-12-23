import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'app_exception.dart';

const _kindByCode = {
  'permission-denied': AppErrorKind.permissionDenied,
  'unavailable': AppErrorKind.network,
  'network-request-failed': AppErrorKind.network,
  'not-found': AppErrorKind.notFound,
  'resource-exhausted': AppErrorKind.busy,
  'invalid-credential': AppErrorKind.invalidCredential,
  // Older codes that Authentication can still return for the same case.
  'user-not-found': AppErrorKind.invalidCredential,
  'wrong-password': AppErrorKind.invalidCredential,
  'email-already-in-use': AppErrorKind.emailInUse,
  'too-many-requests': AppErrorKind.tooManyRequests,
};

/// Converts any caught error to an [AppException].
AppException toAppException(Object error) {
  if (error is AppException) return error;

  final code = error is FirebaseException ? error.code : null;
  // Only the type and code are logged: messages can contain personal data.
  debugPrint('Hata: ${error.runtimeType}, kod: $code');
  return AppException(_kindByCode[code] ?? AppErrorKind.unknown, code: code);
}
