import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/app_notification.dart';
import '../models/record_scope.dart';
import 'record_query.dart';

/// The `notifications` collection.
class NotificationRepository {
  NotificationRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection(Collections.notifications);

  /// Written after the operation that it is about. The operation is not taken
  /// back when this fails, and the record is still on its own page.
  Future<void> send(NewNotification notification) async {
    try {
      await guard(
        () => _notifications.doc(notification.id).set({
          'recipientId': notification.recipientId,
          'type': notification.type.id,
          'sourceType': notification.type.source.id,
          'sourceId': notification.sourceId,
          'params': {
            'subject': notification.subject,
            'startAt': switch (notification.startAt) {
              final time? => Timestamp.fromDate(time),
              null => null,
            },
            'amount': notification.amount,
          },
          'actorId': notification.actorId,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
    } on AppException {
      // Nothing to do for the user.
    }
  }

  /// Latest first. [recipientIds] come from `recipientIdsOf`.
  Future<ResultPage<AppNotification>> list(
    List<String> recipientIds, {
    Object? after,
  }) => _notifications.pageOf(
    RecordScope([
      for (final id in recipientIds) {'recipientId': id},
    ]),
    after: after,
    narrow: (query) => query.orderBy('createdAt', descending: true),
    parse: AppNotification.fromMap,
    compare: (a, b) => b.createdAt.compareTo(a.createdAt),
  );

  /// FR-NTF-03: Changes as soon as a notification arrives.
  Stream<int> unreadCount(List<String> recipientIds) {
    final counts = List.filled(recipientIds.length, 0);
    late final StreamController<int> controller;
    final subscriptions = <StreamSubscription<void>>[];
    controller = StreamController(
      onListen: () {
        for (final (index, id) in recipientIds.indexed) {
          subscriptions.add(
            _unread(id).limit(100).snapshots().listen((found) {
              counts[index] = found.docs.length;
              controller.add(counts.fold(0, (total, unread) => total + unread));
            }, onError: (_) {}),
          );
        }
      },
      onCancel: () => Future.wait([
        for (final subscription in subscriptions) subscription.cancel(),
      ]),
    );
    return controller.stream;
  }

  Query<Map<String, dynamic>> _unread(String recipientId) => _notifications
      .where('recipientId', isEqualTo: recipientId)
      .where('isRead', isEqualTo: false);

  Future<void> markRead(String id) =>
      guard(() => _notifications.doc(id).update({'isRead': true}));

  Future<void> markAllRead(List<String> recipientIds) => guard(() async {
    for (final id in recipientIds) {
      final found = await _unread(id).limit(400).get();
      final batch = _firestore.batch();
      for (final document in found.docs) {
        batch.update(document.reference, {'isRead': true});
      }
      await batch.commit();
    }
  });

  Future<void> delete(String id) =>
      guard(() => _notifications.doc(id).delete());
}
