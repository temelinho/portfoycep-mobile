import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../models/permission.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/office_summary_provider.dart';
import '../../providers/permission_provider.dart';
import '../../widgets/link_row.dart';
import '../invitation/invite_sheet.dart';

/// What an office owner does most often.
class OfficeActionsSection extends StatelessWidget {
  const OfficeActionsSection({super.key});

  Future<void> _invite(BuildContext context) async {
    final summary = context.read<OfficeSummaryProvider>();
    if (await InviteSheet.show(context)) await summary.reload();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<PermissionProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final canInvite = permissions.can(Permission.invitationManage);
    final canEdit = permissions.can(Permission.officeUpdate);
    if (!canInvite && !canEdit) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Ofisiniz', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        if (canInvite) ...[
          LinkRow(
            icon: Icons.mail_outline,
            label: 'Davet gönder',
            description: 'Danışman veya mal sahibi ekleyin',
            onTap: isOnline ? () => _invite(context) : null,
          ),
          const Divider(),
        ],
        if (canEdit)
          LinkRow(
            icon: Icons.apartment_outlined,
            label: 'Ofis bilgileri',
            description: 'Ad, telefon ve adres',
            onTap: () => context.push(AppRoutes.office),
          ),
      ],
    );
  }
}
