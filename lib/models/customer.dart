import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// A person in the customer book of an agent (`customers`).
@immutable
class Customer {
  const Customer({
    required this.id,
    required this.officeId,
    required this.agentId,
    required this.fullName,
    required this.phone,
    this.email,
    this.userId,
  });

  factory Customer.fromMap(String id, Map<String, dynamic> data) {
    if (data case {
      'officeId': final String officeId,
      'agentId': final String agentId,
      'userId': final String? userId,
      'fullName': final String fullName,
      'phone': final String phone,
      'email': final String? email,
    }) {
      return Customer(
        id: id,
        officeId: officeId,
        agentId: agentId,
        userId: userId,
        fullName: fullName,
        phone: phone,
        email: email,
      );
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-customer-document');
  }

  /// A user of the app is added once to the book of an agent.
  static String idOf(String agentId, String userId) => '${agentId}_$userId';

  final String id;
  final String officeId;
  final String agentId;
  final String fullName;
  final String phone;
  final String? email;

  /// Set when the person uses the app.
  final String? userId;
}

/// A `customer_notes` document.
@immutable
class CustomerNote {
  const CustomerNote({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  factory CustomerNote.fromMap(String id, Map<String, dynamic> data) {
    if (data case {
      'text': final String text,
      'createdAt': final Timestamp createdAt,
    }) {
      return CustomerNote(id: id, text: text, createdAt: createdAt.toDate());
    }
    throw AppException(AppErrorKind.unknown, code: 'invalid-customer-note');
  }

  final String id;
  final String text;
  final DateTime createdAt;
}
