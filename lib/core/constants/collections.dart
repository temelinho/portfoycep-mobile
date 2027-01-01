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
  static const properties = 'properties';
  static const propertyImages = 'property_images';
  static const propertyPrivate = 'property_private';
  static const propertyFeatures = 'property_features';
  static const activityLogs = 'activity_logs';
  static const favorites = 'favorites';
  static const appointments = 'appointments';
  static const appointmentPrivate = 'appointment_private';
  static const appointmentSlots = 'appointment_slots';
  static const offers = 'offers';
  static const offerPrivate = 'offer_private';
  static const offerEvents = 'offer_events';
  static const customers = 'customers';
  static const customerNotes = 'customer_notes';
  static const customerRequests = 'customer_requests';
  static const notifications = 'notifications';
}
