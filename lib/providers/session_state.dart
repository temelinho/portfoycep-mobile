import '../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../models/auth_account.dart';

/// Session states from docs/modules/01-account-session.md, section 3.
sealed class SessionState {
  const SessionState();
}

/// Not known yet; the splash screen is shown.
class SessionUnknown extends SessionState {
  const SessionUnknown();
}

/// Somebody is signed in, but the user document could not be read.
class SessionUnreadable extends SessionState {
  const SessionUnreadable(this.error);

  final AppException error;
}

class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

/// The account exists, but the server has no user document for it.
class SessionProfileMissing extends SessionState {
  const SessionProfileMissing(this.account);

  final AuthAccount account;
}

class SessionSignedIn extends SessionState {
  const SessionSignedIn(this.account, this.user);

  final AuthAccount account;
  final AppUser user;
}
