import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../models/account_type.dart';
import '../models/app_user.dart';
import '../models/portfolio_scope.dart';
import '../models/auth_account.dart';
import '../repositories/local_cache_repository.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';
import '../services/connectivity_service.dart';
import 'session_state.dart';

/// Follows the account and its user document, and runs every operation that
/// starts or ends a session (AR-06).
class SessionProvider extends ChangeNotifier {
  SessionProvider({
    required this._auth,
    required this._connectivity,
    required this._users,
    required this._cache,
  }) {
    _accountChanges = _auth.accountChanges.listen((account) {
      _account = account;
      unawaited(_enqueue(_followAccount));
    });
  }

  static const _documentTimeout = Duration(seconds: 15);

  final AuthService _auth;
  final ConnectivityService _connectivity;
  final UserRepository _users;
  final LocalCacheRepository _cache;

  late final StreamSubscription<AuthAccount?> _accountChanges;
  StreamSubscription<UserDocument>? _documentChanges;

  AuthAccount? _account;
  String? _followedUid;
  UserDocument? _document;
  AppException? _documentError;

  /// Completed when the user document arrives or cannot be read.
  Completer<void>? _documentArrival;

  /// The account exists before its document while registering. The state does
  /// not change in between, so the form stays on the screen.
  bool _isRegistering = false;

  bool _isCacheClean = false;
  bool _isFirestoreInUse = false;
  bool _isDisposed = false;

  Future<void> _queue = Future.value();
  Future<void>? _operation;

  SessionState _state = const SessionUnknown();
  SessionState get state => _state;

  AppUser? get user => switch (_state) {
    SessionSignedIn(:final user) => user,
    _ => null,
  };

  /// Whose records the pages of an agent or an office owner list.
  PortfolioScope get scope => switch (user) {
    final user? => PortfolioScope.of(user),
    // For a moment while the session ends, before the router reacts.
    null => const PortfolioScope(officeId: ''),
  };

  /// True while an operation runs. Buttons are disabled meanwhile (AR-09).
  bool get isBusy => _operation != null;

  Future<void> signIn({required String email, required String password}) =>
      _run(() async {
        await _connectivity.ensureOnline();
        await _auth.signIn(email: email, password: password);
      });

  Future<void> register({
    required AccountType accountType,
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) => _run(() async {
    await _connectivity.ensureOnline();
    _isRegistering = true;
    try {
      final account = await _auth.register(email: email, password: password);
      await _createDocument(account, accountType, fullName, phone);
    } finally {
      _isRegistering = false;
      _refreshState();
    }
  });

  /// Continues a registration whose document could not be written.
  Future<void> completeRegistration({
    required AccountType accountType,
    required String fullName,
    required String phone,
  }) => _run(() async {
    await _connectivity.ensureOnline();
    final account = _account;
    if (account == null) return;
    await _createDocument(account, accountType, fullName, phone);
  });

  Future<void> sendPasswordReset(String email) => _run(() async {
    await _connectivity.ensureOnline();
    await _auth.sendPasswordReset(email);
  });

  /// Works without a connection.
  Future<void> signOut() => _run(
    () => _enqueue(() async {
      // Closes the screens that read data before their access ends.
      _setState(const SessionUnknown());
      await _stopFollowing();
      try {
        await _auth.signOut();
        _account = null;
      } finally {
        await _followAccount();
      }
    }),
  );

  /// Reads the user document again after an error.
  Future<void> retry() => _run(
    () => _enqueue(() async {
      await _stopFollowing();
      await _followAccount();
    }),
  );

  Future<void> _createDocument(
    AuthAccount account,
    AccountType accountType,
    String fullName,
    String phone,
  ) async {
    await _users.create(
      account: account,
      accountType: accountType,
      fullName: fullName,
      phone: phone,
    );
    try {
      if (!account.emailVerified) await _auth.sendVerificationEmail();
    } on AppException {
      // The registration is valid; the user can ask for the e-mail again.
    }
    await _waitForDocument();
  }

  Future<void> _waitForDocument() async {
    if (_document is UserFound || _documentError != null) return;
    final arrival = _documentArrival = Completer<void>();
    await arrival.future.timeout(_documentTimeout, onTimeout: () {});
    _documentArrival = null;
  }

  /// Makes the followed document match [_account].
  Future<void> _followAccount() async {
    final account = _account;
    if (_followedUid != null && _followedUid != account?.uid) {
      _setState(const SessionUnknown());
      await _stopFollowing();
    }

    if (account == null) {
      await _clearCache();
      _setState(const SessionSignedOut());
    } else if (_followedUid == null) {
      if (_isFirestoreInUse) await _clearCache();
      if (!_isRegistering) _setState(const SessionUnknown());
      _follow(account.uid);
    } else {
      _refreshState();
    }
  }

  void _follow(String uid) {
    _followedUid = uid;
    _isFirestoreInUse = true;
    _isCacheClean = false;
    _documentChanges = _users
        .watch(uid)
        .listen(
          (document) {
            _document = document;
            _documentError = null;
            if (document is UserFound) _completeArrival();
            _refreshState();
          },
          onError: (Object error) {
            _documentError = error as AppException;
            _completeArrival();
            _refreshState();
          },
        );
  }

  Future<void> _stopFollowing() async {
    final changes = _documentChanges;
    _documentChanges = null;
    _followedUid = null;
    _document = null;
    _documentError = null;
    await changes?.cancel();
  }

  /// K20: The next person on this device must not see the old data. A failure
  /// does not undo the sign-out; the next sign-in or start tries again.
  Future<void> _clearCache() async {
    if (_isCacheClean) return;
    try {
      await _cache.clear(isInUse: _isFirestoreInUse);
      _isCacheClean = true;
      _isFirestoreInUse = false;
    } on AppException {
      // Already written to the debug log.
    }
  }

  void _refreshState() {
    final account = _account;
    if (_isRegistering || account == null || account.uid != _followedUid) {
      return;
    }
    if (_documentError case final error?) {
      _setState(SessionUnreadable(error));
      return;
    }
    switch (_document) {
      case UserFound(:final user):
        _setState(SessionSignedIn(account, user));
      case UserMissing():
        _setState(SessionProfileMissing(account));
      case UserNotCached():
        _setState(SessionUnreadable(AppException(AppErrorKind.network)));
      case null:
        break;
    }
  }

  void _completeArrival() {
    final arrival = _documentArrival;
    if (arrival != null && !arrival.isCompleted) arrival.complete();
  }

  void _setState(SessionState state) {
    _state = state;
    if (!_isDisposed) notifyListeners();
  }

  /// Account changes and sign-outs run one after another, so a new session
  /// cannot start before the old data is deleted.
  Future<void> _enqueue(Future<void> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.catchError((Object _) {});
    return result;
  }

  /// Runs one operation at a time. A second call gets the running one.
  Future<void> _run(Future<void> Function() action) {
    if (_operation case final running?) return running;
    final operation = action().whenComplete(() {
      _operation = null;
      if (!_isDisposed) notifyListeners();
    });
    _operation = operation;
    notifyListeners();
    return operation;
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_accountChanges.cancel());
    unawaited(_documentChanges?.cancel());
    super.dispose();
  }
}
