import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_notification.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/icon_box.dart';
import '../shared/list_page.dart';
import '../shared/run_action.dart';

/// SCR-23.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _open(BuildContext context, AppNotification notification) {
    unawaited(_markRead(context.read<NotificationsProvider>(), notification));
    final id = notification.sourceId;
    switch (notification.type.source) {
      case NotificationSource.appointment:
        context.push(AppRoutes.appointmentPath(id));
      case NotificationSource.offer:
        context.push(AppRoutes.offerPath(id));
      case NotificationSource.property:
        context.push(AppRoutes.propertyPath(id));
      // A tab of the bottom menu, which cannot open on top of a page.
      case NotificationSource.invitation:
        context.go(AppRoutes.invitations);
    }
  }

  static Future<void> _markRead(
    NotificationsProvider notifications,
    AppNotification notification,
  ) async {
    try {
      await notifications.markRead(notification);
    } on AppException {
      // The record opens anyway; the mark stays until the next time.
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<NotificationsProvider>();
    final hasUnread = context.watch<UnreadCountProvider>().count > 0;
    final isOnline = context.watch<ConnectivityProvider>().isOnline;

    return ListPage(
      title: 'Bildirimler',
      list: notifications,
      emptyMessage: 'Yeni bildiriminiz yok.',
      emptyIcon: Icons.notifications_none,
      action: IconButton(
        tooltip: 'Tümünü okundu yap',
        icon: const Icon(Icons.done_all),
        onPressed: hasUnread && isOnline
            ? () => runAction(context, notifications.markAllRead)
            : null,
      ),
      itemBuilder: (context, notification) => _NotificationRow(
        notification: notification,
        onTap: () => _open(context, notification),
        onDelete: isOnline
            ? () => runAction(
                context,
                () => notifications.delete(notification),
                done: 'Bildirim silindi.',
              )
            : null,
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final startAt = notification.startAt;
    final amount = notification.amount;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: IconBox(switch (notification.type.source) {
        NotificationSource.appointment => Icons.event_outlined,
        NotificationSource.offer => Icons.handshake_outlined,
        NotificationSource.property => Icons.home_work_outlined,
        NotificationSource.invitation => Icons.mail_outline,
      }),
      title: Row(
        children: [
          // Not by color alone: screen readers hear the mark.
          if (!notification.isRead) ...[
            Icon(
              Icons.circle,
              size: 10,
              color: Theme.of(context).colorScheme.primary,
              semanticLabel: 'Okunmadı',
            ),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(notification.type.title)),
        ],
      ),
      subtitle: Text(
        [
          notification.subject,
          if (startAt != null)
            'Randevu saati: ${Formatters.shortDateTime(startAt)}',
          if (amount != null) Formatters.money(amount),
          Formatters.shortDateTime(notification.createdAt),
        ].join('\n'),
      ),
      trailing: IconButton(
        tooltip: 'Bildirimi sil',
        icon: const Icon(Icons.close),
        onPressed: onDelete,
      ),
      onTap: onTap,
    );
  }
}
