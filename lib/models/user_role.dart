/// Role of an account. [id] is the value stored in Firestore (AR-24) and the
/// document id in the `roles` collection.
enum UserRole {
  officeOwner('office_owner', 'Ofis yöneticisi'),
  agent('agent', 'Emlak danışmanı'),
  propertyOwner('property_owner', 'Mal sahibi'),
  customer('customer', 'Müşteri');

  const UserRole(this.id, this.label);

  final String id;
  final String label;

  /// Returns null for an unknown value, so that the caller never falls back
  /// to a role by accident.
  static UserRole? tryParse(Object? id) {
    for (final role in values) {
      if (role.id == id) return role;
    }
    return null;
  }
}
