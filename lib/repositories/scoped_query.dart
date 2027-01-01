import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/portfolio_scope.dart';

extension ScopedQuery on Query<Map<String, dynamic>> {
  /// Adds the filters that Security Rules require from an agent or an office
  /// owner.
  Query<Map<String, dynamic>> scopedTo(
    PortfolioScope scope, {
    String agentField = 'agentId',
  }) {
    final office = where('officeId', isEqualTo: scope.officeId);
    final agentId = scope.agentId;
    return agentId == null
        ? office
        : office.where(agentField, isEqualTo: agentId);
  }
}
