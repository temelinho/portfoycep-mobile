import 'package:flutter/foundation.dart';

import 'app_user.dart';
import 'user_role.dart';

/// Whose appointments and offers a list shows. Security Rules require the
/// same filters. A property owner needs one query for each owner record.
@immutable
class RecordScope {
  const RecordScope(this.queries);

  factory RecordScope.of(AppUser user) => RecordScope(switch (user.role) {
    UserRole.customer => [
      {'customerId': user.id},
    ],
    UserRole.agent => [
      {'officeId': user.officeId ?? '', 'agentId': user.id},
    ],
    UserRole.officeOwner => [
      {'officeId': user.officeId ?? ''},
    ],
    UserRole.propertyOwner => [
      for (final id in user.ownerIds) {'ownerId': id},
    ],
  });

  /// Required value of each field, for every query.
  final List<Map<String, String>> queries;

  @override
  bool operator ==(Object other) =>
      other is RecordScope && '${other.queries}' == '$queries';

  @override
  int get hashCode => '$queries'.hashCode;
}
