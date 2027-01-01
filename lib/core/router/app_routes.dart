/// Route paths from docs/05-ui-ux-guidelines.md, section 2.
/// Each module adds its own paths together with its screens.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const profile = '/profile';
  static const settings = '/settings';
  static const newOffice = '/office/new';
  static const office = '/office';
  static const invitations = '/invitations';
  static const myInvitations = '/my-invitations';
  static const agents = '/agents';
  static const agentDetail = '/agents/:id';

  static const owners = '/owners';

  static String agentPath(String id) => '/agents/$id';

  /// Added to [home] when somebody opens a page that their role may not see.
  static const accessDenied = 'erisim-yok';
}
