import '../../models/account_type.dart';
import '../../models/user_role.dart';
import '../../providers/session_state.dart';
import 'app_routes.dart';

const _signedOutPaths = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

/// Pages of customer accounts only (BR-20).
const _customerPaths = {
  AppRoutes.favorites,
  AppRoutes.newAppointment,
  AppRoutes.requests,
  AppRoutes.newRequest,
  AppRoutes.editRequest,
  AppRoutes.requestMatches,
};

/// Decides which page a session may open (AR-12). Returns null to stay on
/// [path]. [allowedRoles] has the roles of each protected page.
/// [hasRoleChanged] is true when the role changed while [path] was open: the
/// page closes without a warning, because the user did nothing wrong.
///
/// This only guides the user; Security Rules protect the data.
String? sessionRedirect({
  required SessionState session,
  required String? path,
  required Map<String, Set<UserRole>> allowedRoles,
  bool hasRoleChanged = false,
}) {
  String? openOnly(String target) => path == target ? null : target;

  switch (session) {
    case SessionUnknown() || SessionUnreadable():
      return openOnly(AppRoutes.splash);
    case SessionSignedOut():
      return _signedOutPaths.contains(path) ? null : AppRoutes.login;
    case SessionProfileMissing():
      return openOnly(AppRoutes.register);
    case SessionSignedIn(:final user):
      if (path == AppRoutes.splash || _signedOutPaths.contains(path)) {
        return AppRoutes.home;
      }
      final roles = allowedRoles[path];
      // Accounts of every type start as customers (K33).
      final mayFoundOffice = user.accountType == AccountType.officeOwner;
      if ((roles == null || roles.contains(user.role)) &&
          (path != AppRoutes.newOffice || mayFoundOffice) &&
          (user.isCustomer || !_customerPaths.contains(path))) {
        return null;
      }
      return hasRoleChanged
          ? AppRoutes.home
          : '${AppRoutes.home}?${AppRoutes.accessDenied}';
  }
}
