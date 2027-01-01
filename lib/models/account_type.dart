import 'user_role.dart';

/// Chosen once at registration (K32). It grants nothing: it only limits which
/// role the account can get later. [id] is the value stored in Firestore.
enum AccountType {
  officeOwner('office_owner', 'Ofis yöneticisi'),
  agent('agent', 'Emlak danışmanı'),
  customer('customer', 'Müşteri veya mal sahibi');

  const AccountType(this.id, this.label);

  final String id;
  final String label;

  /// Returns null for an unknown value.
  static AccountType? tryParse(Object? id) {
    for (final type in values) {
      if (type.id == id) return type;
    }
    return null;
  }

  /// The type of an account that was created before types existed (K35).
  static AccountType ofRole(UserRole role) => switch (role) {
    UserRole.officeOwner => officeOwner,
    UserRole.agent => agent,
    UserRole.propertyOwner || UserRole.customer => customer,
  };

  /// Whether an invitation for [role] can be accepted (BR-03).
  bool canBecome(UserRole role) => ofRole(role) == this;
}
