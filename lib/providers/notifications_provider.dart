import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../repositories/notification_repository.dart';
import '../services/connectivity_service.dart';
import 'paged_list.dart';
import 'session_state.dart';

/// Notifications of the signed-in user (SCR-23).
class NotificationsProvider extends PagedList<AppNotification> {
  NotificationsProvider({
    required this._notifications,
    required this._connectivity,
    required this._recipientIds,
  }) : super((after) => _notifications.list(_recipientIds, after: after));

  final NotificationRepository _notifications;
  final ConnectivityService _connectivity;
  final List<String> _recipientIds;

  /// The page of the record opens without waiting for this.
  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;
    await _change(() => _notifications.markRead(notification.id));
  }

  Future<void> markAllRead() =>
      _change(() => _notifications.markAllRead(_recipientIds));

  Future<void> delete(AppNotification notification) =>
      _change(() => _notifications.delete(notification.id));

  Future<void> _change(Future<void> Function() action) async {
    await _connectivity.ensureOnline();
    await action();
    await refresh();
  }
}

/// FR-NTF-03: Follows the number of unread notifications.
class UnreadCountProvider extends ChangeNotifier {
  UnreadCountProvider(this._notifications);

  final NotificationRepository _notifications;
  StreamSubscription<int>? _subscription;
  List<String> _recipientIds = const [];

  int _count = 0;
  int get count => _count;

  void follow(SessionState session) {
    final ids = switch (session) {
      SessionSignedIn(:final user) => recipientIdsOf(user),
      _ => const <String>[],
    };
    if (listEquals(ids, _recipientIds)) return;
    _recipientIds = ids;
    unawaited(_subscription?.cancel());
    _count = 0;
    _subscription = ids.isEmpty
        ? null
        : _notifications.unreadCount(ids).listen((count) {
            _count = count;
            notifyListeners();
          });
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
