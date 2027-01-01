import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// The changed field of a property. [id] is the field name (K45).
enum LoggedChange {
  price('price'),
  status('status'),
  agent('agentId');

  const LoggedChange(this.id);

  final String id;
}

/// An `activity_logs` document (FR-PRP-10).
@immutable
class ActivityLog {
  const ActivityLog({
    required this.propertyId,
    required this.actorName,
    required this.change,
    required this.oldValue,
    required this.newValue,
    required this.createdAt,
    this.note,
  });

  factory ActivityLog.fromMap(String id, Map<String, dynamic> data) {
    final change = LoggedChange.values
        .where((change) => change.id == data['action'])
        .firstOrNull;
    if (data
        case {
          'targetId': final String propertyId,
          'actorName': final String actorName,
          'oldValue': final Object oldValue,
          'newValue': final Object newValue,
          'note': final String? note,
          'createdAt': final Timestamp createdAt,
        }
        when change != null) {
      return ActivityLog(
        propertyId: propertyId,
        actorName: actorName,
        change: change,
        oldValue: oldValue,
        newValue: newValue,
        note: note,
        createdAt: createdAt.toDate(),
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-log-document');
  }

  final String propertyId;
  final String actorName;
  final LoggedChange change;
  final Object oldValue;
  final Object newValue;
  final String? note;
  final DateTime createdAt;
}
