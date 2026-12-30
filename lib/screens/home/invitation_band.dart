import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/status_colors.dart';

/// Leads to the waiting invitations of a customer or property owner.
class InvitationBand extends StatelessWidget {
  const InvitationBand({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context)
        .extension<StatusColors>()!
        .of(StatusTone.pending);

    return Card(
      color: colors.background,
      child: ListTile(
        textColor: colors.foreground,
        iconColor: colors.foreground,
        leading: const Icon(Icons.mail_outline),
        title: Text('$count davetiniz var'),
        subtitle: const Text('Ofisi görmek ve yanıtlamak için açın.'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.myInvitations),
      ),
    );
  }
}
