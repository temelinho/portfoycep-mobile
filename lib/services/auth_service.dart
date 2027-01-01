import 'package:firebase_auth/firebase_auth.dart';

import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../models/auth_account.dart';

/// E-mail and password accounts in Firebase Authentication.
class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  /// When the current user last asked for a verification e-mail, in this run
  /// of the app.
  DateTime? get verificationSentAt => _verificationSentAt;
  DateTime? _verificationSentAt;

  /// Emits the saved session first, then every sign-in, sign-out and refresh.
  /// Null means that nobody is signed in.
  Stream<AuthAccount?> get accountChanges => _auth.userChanges().map(_account);

  Future<AuthAccount> register({
    required String email,
    required String password,
  }) => guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _account(credential.user)!;
  });

  Future<void> signIn({required String email, required String password}) =>
      guard(
        () =>
            _auth.signInWithEmailAndPassword(email: email, password: password),
      );

  /// Succeeds for an unknown address too, so that nobody can find out who has
  /// an account.
  Future<void> sendPasswordReset(String email) => guard(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') rethrow;
    }
  });

  Future<void> sendVerificationEmail() => guard(() async {
    await _currentUser.sendEmailVerification();
    _verificationSentAt = DateTime.now();
  });

  /// Reads the verification state again from the server. Security Rules see
  /// the new state only after the token is renewed as well.
  Future<AuthAccount> refreshAccount() => guard(() async {
    await _currentUser.reload();
    final user = _currentUser;
    if (user.emailVerified) await user.getIdToken(true);
    return _account(user)!;
  });

  /// Proves to the local mail server who is signed in.
  Future<String> idToken() => guard(
    () async =>
        await _currentUser.getIdToken() ??
        (throw AppException(AppErrorKind.unknown, code: 'no-id-token')),
  );

  /// Works without a connection.
  Future<void> signOut() => guard(() async {
    await _auth.signOut();
    _verificationSentAt = null;
  });

  User get _currentUser =>
      _auth.currentUser ??
      (throw AppException(AppErrorKind.unknown, code: 'no-current-user'));

  static AuthAccount? _account(User? user) => user == null
      ? null
      : AuthAccount(
          uid: user.uid,
          email: user.email ?? '',
          emailVerified: user.emailVerified,
        );
}
