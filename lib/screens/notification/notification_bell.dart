import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../providers/notifications_provider.dart';

/// Opens the notifications and shows how many are unread (FR-NTF-03).
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<UnreadCountProvider>().count;
    return IconButton(
      tooltip: count == 0 ? 'Bildirimler' : 'Bildirimler, $count okunmamış',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: const Icon(Icons.notifications_none),
      ),
      onPressed: () => context.push(AppRoutes.notifications),
    );
  }
}
