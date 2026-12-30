/// Firestore collection names from docs/04-database-design.md.
/// Each module adds its own.
abstract final class Collections {
  static const users = 'users';
  static const roles = 'roles';
  static const locations = 'locations';
  static const offices = 'offices';
  static const invitations = 'invitations';
  static const owners = 'owners';
  static const agents = 'agents';
}
