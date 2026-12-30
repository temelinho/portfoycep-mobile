import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/invitation.dart';
import '../models/owner.dart';
import '../models/user_role.dart';
import 'guarded_transaction.dart';
import 'paged_query.dart';

/// The `invitations` collection, and the `owners` records made with it.
class InvitationRepository {
  InvitationRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _invitations =>
      _firestore.collection(Collections.invitations);

  CollectionReference<Map<String, dynamic>> get _owners =>
      _firestore.collection(Collections.owners);

  /// Made before writing, so that trying again sends one invitation (AR-21).
  String newId() => _invitations.doc().id;
  String newOwnerId() => _owners.doc().id;

  /// Newest first. [isPending] selects the ones without or with a result.
  Future<ResultPage<Invitation>> sent(
    String officeId, {
    required bool isPending,
    Object? after,
  }) {
    final office = _invitations.where('officeId', isEqualTo: officeId);
    final filtered = isPending
        ? office.where('status', isEqualTo: InvitationStatus.pending.id)
        : office.where(
            'status',
            whereIn: [
              for (final status in InvitationStatus.values)
                if (status != InvitationStatus.pending) status.id,
            ],
          );
    return filtered
        .orderBy('createdAt', descending: true)
        .page(after, Invitation.fromMap);
  }

  Future<int> countPending(String officeId) => guard(() async {
    final result = await _pendingOf(officeId).count().get();
    return result.count ?? 0;
  });

  Future<void> inviteAgent({
    required String id,
    required String officeId,
    required String email,
  }) => _send(id, officeId, email, UserRole.agent, null, (_) async => null);

  /// Creates the owner record in the same transaction (K26).
  Future<void> inviteNewOwner({
    required String id,
    required String email,
    required Owner owner,
  }) => _send(
    id,
    owner.officeId,
    email,
    UserRole.propertyOwner,
    owner.id,
    (transaction) async =>
        () => transaction.set(_owners.doc(owner.id), {
          'officeId': owner.officeId,
          'createdBy': owner.createdBy,
          'fullName': owner.fullName,
          'phone': owner.phone,
          'userId': null,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
  );

  /// Sends the same invitation once more, with the same owner record.
  Future<void> sendAgain({
    required String id,
    required Invitation invitation,
  }) => _send(
    id,
    invitation.officeId,
    invitation.email,
    invitation.role,
    invitation.ownerId,
    (transaction) async {
      final ownerId = invitation.ownerId;
      if (ownerId == null) return null;
      final owner = await transaction.get(_owners.doc(ownerId));
      if (owner.data()?['userId'] != null) {
        throw AppException.rule('Bu mal sahibi zaten hesabına bağlı.');
      }
      return null;
    },
  );

  /// [prepare] reads what it needs and returns its write, if there is one: a
  /// transaction reads before it writes.
  Future<void> _send(
    String id,
    String officeId,
    String email,
    UserRole role,
    String? ownerId,
    Future<void Function()?> Function(Transaction transaction) prepare,
  ) async {
    // Rules cannot run queries, so only the app checks this.
    final waiting = await guard(
      () => _pendingOf(officeId).where('email', isEqualTo: email).get(),
    );
    if (waiting.docs.any((document) => document.id == id)) return;
    if (waiting.docs.isNotEmpty) {
      throw AppException.rule('Bu adrese bekleyen bir davetiniz var.');
    }

    await _firestore.guardedTransaction((transaction) async {
      final office = await transaction.get(
        _firestore.collection(Collections.offices).doc(officeId),
      );
      final write = await prepare(transaction);
      write?.call();
      transaction.set(_invitations.doc(id), {
        'officeId': officeId,
        'officeName': office.data()?['name'],
        'email': email,
        'role': role.id,
        'ownerId': ownerId,
        'status': InvitationStatus.pending.id,
        'respondedBy': null,
        'respondedAt': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> cancel(String id) =>
      _firestore.guardedTransaction((transaction) async {
        final document = _invitations.doc(id);
        final data = (await transaction.get(document)).data();
        if (data?['status'] != InvitationStatus.pending.id) {
          throw AppException.rule('Bu davet artık geçerli değil.');
        }
        transaction.update(document, {
          'status': InvitationStatus.cancelled.id,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

  Query<Map<String, dynamic>> _pendingOf(String officeId) => _invitations
      .where('officeId', isEqualTo: officeId)
      .where('status', isEqualTo: InvitationStatus.pending.id);
}
