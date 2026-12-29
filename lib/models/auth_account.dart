import 'package:flutter/foundation.dart';

/// The signed-in Authentication account, without the Firebase type (AR-01).
@immutable
class AuthAccount {
  const AuthAccount({
    required this.uid,
    required this.email,
    required this.emailVerified,
  });

  final String uid;
  final String email;
  final bool emailVerified;

  @override
  bool operator ==(Object other) =>
      other is AuthAccount &&
      other.uid == uid &&
      other.email == email &&
      other.emailVerified == emailVerified;

  @override
  int get hashCode => Object.hash(uid, email, emailVerified);
}
