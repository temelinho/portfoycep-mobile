import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/collections.dart';
import '../core/errors/error_mapper.dart';
import '../models/account_type.dart';
import '../models/app_user.dart';
import '../models/auth_account.dart';
import '../models/user_role.dart';
import 'guarded_transaction.dart';

/// What is known about a user document.
@immutable
sealed class UserDocument {
  const UserDocument();
}

class UserFound extends UserDocument {
  const UserFound(this.user);

  final AppUser user;

  @override
  bool operator ==(Object other) => other is UserFound && other.user == user;

  @override
  int get hashCode => user.hashCode;
}

/// The server confirmed that there is no document.
class UserMissing extends UserDocument {
  const UserMissing();
}

/// Not in the local cache and the server has not answered yet. The document
/// may well exist.
class UserNotCached extends UserDocument {
  const UserNotCached();
}

/// The `users` collection.
///
/// Writes run in transactions: they reach the server or fail, and are never
/// queued while there is no connection (AR-20).
class UserRepository {
  UserRepository(this._firestore);

  final FirebaseFirestore _firestore;

  /// Follows the document in real time (AR-13).
  Stream<UserDocument> watch(String uid) => _document(uid)
      // Without metadata changes, a missing document that the server confirms
      // later would stay "not cached".
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => interpret(
          uid,
          snapshot.data(),
          isFromCache: snapshot.metadata.isFromCache,
        ),
      )
      .handleError(
        (Object error, StackTrace stack) =>
            Error.throwWithStackTrace(toAppException(error), stack),
      )
      .distinct();

  @visibleForTesting
  static UserDocument interpret(
    String uid,
    Map<String, dynamic>? data, {
    required bool isFromCache,
  }) {
    if (data != null) return UserFound(AppUser.fromMap(uid, data));
    return isFromCache ? const UserNotCached() : const UserMissing();
  }

  /// Writes the document of a new account. Every role starts as a customer;
  /// [accountType] limits what it can become (K33). Does nothing when it exists, so
  /// it is safe to try again after a lost answer.
  Future<void> create({
    required AuthAccount account,
    required AccountType accountType,
    required String fullName,
    required String phone,
  }) => _firestore.guardedTransaction((transaction) async {
    final document = _document(account.uid);
    if ((await transaction.get(document)).exists) return;

    transaction.set(document, {
      'fullName': fullName,
      'email': account.email.toLowerCase(),
      'phone': phone,
      'role': UserRole.customer.id,
      'accountType': accountType.id,
      'officeId': null,
      'invitationId': null,
      'ownerIds': <String>[],
      'avatar': null,
      'consentAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  /// Saves the fields that users may change themselves (AU-01). The public
  /// card of an agent changes with them.
  Future<void> updateProfile(AppUser user) =>
      _firestore.guardedTransaction((transaction) async {
        final avatar = user.avatar;
        final changes = {
          'fullName': user.fullName,
          'phone': user.phone,
          'avatar': avatar == null ? null : Blob(avatar),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        transaction.update(_document(user.id), changes);
        if (user.role == UserRole.agent) {
          transaction.update(
            _firestore.collection(Collections.agents).doc(user.id),
            changes,
          );
        }
      });

  DocumentReference<Map<String, dynamic>> _document(String uid) =>
      _firestore.collection(Collections.users).doc(uid);
}
