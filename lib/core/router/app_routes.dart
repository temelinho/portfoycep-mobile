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

  static const search = '/search';
  static const favorites = '/favorites';
  static const owners = '/owners';
  static const portfolio = '/portfolio';
  static const newProperty = '/properties/new';
  static const property = '/properties/:id';
  static const editProperty = '/properties/:id/edit';
  static const appointments = '/appointments';
  static const appointment = '/appointments/:id';
  static const newAppointment = '/properties/:id/appointment';
  static const offers = '/offers';
  static const offer = '/offers/:id';
  static const notifications = '/notifications';
  static const agentProperties = '/agents/:id/properties';

  static String agentPath(String id) => '/agents/$id';
  static String agentPropertiesPath(String id) => '/agents/$id/properties';
  static String propertyPath(String id) => '/properties/$id';
  static String newAppointmentPath(String id) => '/properties/$id/appointment';
  static String offerPath(String id) => '/offers/$id';
  static String appointmentPath(String id) => '/appointments/$id';
  static String editPropertyPath(String id) => '/properties/$id/edit';

  /// Added to [home] when somebody opens a page that their role may not see.
  static const accessDenied = 'erisim-yok';
}
