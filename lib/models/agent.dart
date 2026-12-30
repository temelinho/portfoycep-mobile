import 'package:cloud_firestore/cloud_firestore.dart' show Blob, Timestamp;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

enum AgentStatus {
  active('active'),

  /// Removed from the office. The card stays for old records.
  left('left');

  const AgentStatus(this.id);

  final String id;

  static AgentStatus? tryParse(Object? id) {
    for (final status in values) {
      if (status.id == id) return status;
    }
    return null;
  }
}

/// An `agents/{uid}` document: the card of an agent that everybody can read.
@immutable
class Agent {
  const Agent({
    required this.id,
    required this.officeId,
    required this.officeName,
    required this.fullName,
    required this.phone,
    required this.status,
    required this.openPropertyCount,
    required this.joinedAt,
    this.avatar,
  });

  factory Agent.fromMap(String id, Map<String, dynamic> data) {
    final status = AgentStatus.tryParse(data['status']);
    if (data
        case {
          'officeId': final String officeId,
          'officeName': final String officeName,
          'fullName': final String fullName,
          'phone': final String phone,
          'avatar': final Blob? avatar,
          'openPropertyCount': final int openPropertyCount,
          'joinedAt': final Timestamp joinedAt,
        }
        when status != null) {
      return Agent(
        id: id,
        officeId: officeId,
        officeName: officeName,
        fullName: fullName,
        phone: phone,
        avatar: avatar?.bytes,
        status: status,
        openPropertyCount: openPropertyCount,
        joinedAt: joinedAt.toDate(),
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-agent-document');
  }

  /// The `uid` of the agent.
  final String id;
  final String officeId;
  final String officeName;
  final String fullName;
  final String phone;

  /// JPEG bytes, at most 20 KB.
  final Uint8List? avatar;
  final AgentStatus status;

  /// Drafts, published and paused properties (BR-04).
  final int openPropertyCount;
  final DateTime joinedAt;

  /// Why this agent cannot be removed while [openPropertyCount] is not zero.
  String get handOverFirst =>
      'Önce $openPropertyCount ilanını başka bir danışmana devredin.';
}
