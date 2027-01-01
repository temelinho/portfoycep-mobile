import 'package:flutter/foundation.dart';

import 'app_user.dart';
import 'user_role.dart';

/// Whose records are listed: the whole office, or one agent in it. Security
/// Rules reject a query without these filters (AU-11).
@immutable
class PortfolioScope {
  const PortfolioScope({required this.officeId, this.agentId});

  /// An agent sees their own records, the office owner all of them.
  PortfolioScope.of(AppUser user)
    : officeId = user.officeId ?? '',
      agentId = user.role == UserRole.agent ? user.id : null;

  final String officeId;
  final String? agentId;

  @override
  bool operator ==(Object other) =>
      other is PortfolioScope &&
      other.officeId == officeId &&
      other.agentId == agentId;

  @override
  int get hashCode => Object.hash(officeId, agentId);
}
