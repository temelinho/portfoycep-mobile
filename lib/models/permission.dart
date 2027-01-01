/// Permissions from docs/06-authentication-authorization.md, section 3. [id]
/// is the value in the `roles` documents.
enum Permission {
  officeCreate('office.create'),
  officeUpdate('office.update'),
  invitationManage('invitation.manage'),
  agentRemove('agent.remove'),
  propertyCreate('property.create'),
  propertyUpdate('property.update'),
  propertyDelete('property.delete'),
  propertyTransfer('property.transfer'),
  ownerManage('owner.manage'),
  customerRead('customer.read'),
  customerManage('customer.manage'),
  favoriteManage('favorite.manage'),
  appointmentCreate('appointment.create'),
  appointmentDecide('appointment.decide'),
  appointmentCancel('appointment.cancel'),
  offerCreate('offer.create'),
  offerDecide('offer.decide'),
  requestManage('request.manage'),
  requestMatch('request.match'),
  reportView('report.view'),
  logView('log.view');

  const Permission(this.id);

  final String id;

  /// Need a customer account as well (BR-20).
  static const ofCustomers = {
    favoriteManage,
    appointmentCreate,
    offerCreate,
    requestManage,
  };

  static Permission? tryParse(Object? id) {
    for (final permission in values) {
      if (permission.id == id) return permission;
    }
    return null;
  }
}
