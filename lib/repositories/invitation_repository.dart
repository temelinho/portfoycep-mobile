import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/agent.dart';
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

  /// Waiting invitations for a verified address, newest first.
  Future<List<Invitation>> received(String email) => guard(() async {
    final found = await _invitations
        .where('email', isEqualTo: email)
        .where('status', isEqualTo: InvitationStatus.pending.id)
        .get();
    return [
      for (final document in found.docs)
        Invitation.fromMap(document.id, document.data()),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  });

  /// The address of an agent, from the invitation that they accepted. It is
  /// not on their card, because every signed-in user can read cards.
  Future<String?> agentEmail({
    required String officeId,
    required String agentId,
  }) => guard(() async {
    final found = await _invitations
        .where('officeId', isEqualTo: officeId)
        .where('respondedBy', isEqualTo: agentId)
        .where('status', isEqualTo: InvitationStatus.accepted.id)
        .limit(1)
        .get();
    if (found.docs.isEmpty) return null;
    final document = found.docs.single;
    return Invitation.fromMap(document.id, document.data()).email;
  });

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
    (transaction) => _ensureNotLinked(transaction, invitation.ownerId),
  );

  /// Invites somebody who is already in the records of the office.
  Future<void> inviteSavedOwner({
    required String id,
    required String email,
    required Owner owner,
  }) => _send(
    id,
    owner.officeId,
    email,
    UserRole.propertyOwner,
    owner.id,
    (transaction) => _ensureNotLinked(transaction, owner.id),
  );

  Future<Null> _ensureNotLinked(
    Transaction transaction,
    String? ownerId,
  ) async {
    if (ownerId == null) return null;
    final owner = await transaction.get(_owners.doc(ownerId));
    if (owner.data()?['userId'] != null) {
      throw AppException.rule('Bu mal sahibi zaten hesabına bağlı.');
    }
    return null;
  }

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
        _ensurePending((await transaction.get(document)).data());
        transaction.update(document, {
          'status': InvitationStatus.cancelled.id,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

  /// Changes the invitation, the role of the user, and the agent card or owner
  /// record together (AR-19). The rules check them against each other.
  Future<void> accept(Invitation invitation, {required String uid}) =>
      _firestore.guardedTransaction((transaction) async {
        final document = _invitations.doc(invitation.id);
        final answer = (await transaction.get(document)).data();
        // Already done by an earlier try whose answer was lost.
        if (answer?['status'] == InvitationStatus.accepted.id &&
            answer?['respondedBy'] == uid) {
          return;
        }
        _ensurePending(answer);

        final userDocument = _firestore.collection(Collections.users).doc(uid);
        final user = (await transaction.get(userDocument)).data();
        if (user == null) throw AppException(AppErrorKind.notFound);

        final void Function() join;
        if (invitation.role == UserRole.agent) {
          final card = _firestore.collection(Collections.agents).doc(uid);
          final isNew = !(await transaction.get(card)).exists;
          join = () {
            transaction.update(userDocument, {
              'role': UserRole.agent.id,
              'officeId': invitation.officeId,
              'invitationId': invitation.id,
              'updatedAt': FieldValue.serverTimestamp(),
            });
            final data = {
              'officeId': invitation.officeId,
              'officeName': answer?['officeName'],
              'fullName': user['fullName'],
              'phone': user['phone'],
              'avatar': user['avatar'],
              'status': AgentStatus.active.id,
              'openPropertyCount': 0,
              'joinedAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            };
            if (isNew) {
              transaction.set(card, {
                ...data,
                'createdAt': FieldValue.serverTimestamp(),
              });
            } else {
              // The card of an agent who was removed before (K27).
              transaction.update(card, data);
            }
          };
        } else {
          final ownerId = invitation.ownerId!;
          final ownerIds = (user['ownerIds'] as List).cast<String>();
          join = () => transaction
            ..update(userDocument, {
              'role': UserRole.propertyOwner.id,
              'ownerIds': [...ownerIds, ownerId],
              'invitationId': invitation.id,
              'updatedAt': FieldValue.serverTimestamp(),
            })
            // The invited user may not read this record before it is linked.
            ..update(_owners.doc(ownerId), {
              'userId': uid,
              'updatedAt': FieldValue.serverTimestamp(),
            });
        }

        join();
        _respond(transaction, document, uid, InvitationStatus.accepted);
      });

  Future<void> reject(String id, {required String uid}) =>
      _firestore.guardedTransaction((transaction) async {
        final document = _invitations.doc(id);
        _ensurePending((await transaction.get(document)).data());
        _respond(transaction, document, uid, InvitationStatus.rejected);
      });

  static void _respond(
    Transaction transaction,
    DocumentReference<Map<String, dynamic>> document,
    String uid,
    InvitationStatus status,
  ) => transaction.update(document, {
    'status': status.id,
    'respondedBy': uid,
    'respondedAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });

  static void _ensurePending(Map<String, dynamic>? invitation) {
    if (invitation?['status'] == InvitationStatus.pending.id) return;
    throw AppException.rule('Bu davet artık geçerli değil.');
  }

  Query<Map<String, dynamic>> _pendingOf(String officeId) => _invitations
      .where('officeId', isEqualTo: officeId)
      .where('status', isEqualTo: InvitationStatus.pending.id);
}
