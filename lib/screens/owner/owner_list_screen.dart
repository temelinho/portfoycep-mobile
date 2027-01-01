import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/owner.dart';
import '../../models/permission.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/owners_provider.dart';
import '../../providers/permission_provider.dart';
import '../../widgets/user_avatar.dart';
import '../invitation/invite_sheet.dart';
import '../shared/add_button.dart';
import '../shared/list_page.dart';
import 'owner_sheet.dart';

/// SCR-18.
class OwnerListScreen extends StatelessWidget {
  const OwnerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final owners = context.watch<OwnersProvider>();
    final permissions = context.watch<PermissionProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final canManage = permissions.can(Permission.ownerManage) && isOnline;
    final canInvite = permissions.can(Permission.invitationManage) && isOnline;

    Future<void> open([Owner? owner]) async {
      if (await OwnerSheet.show(context, owner: owner) != null) {
        await owners.reload();
      }
    }

    return ListPage(
      title: 'Mal sahipleri',
      list: owners,
      emptyMessage: 'Henüz mal sahibi kaydı yok.',
      emptyIcon: Icons.key_outlined,
      emptyActionLabel: canManage ? 'Mal sahibi ekle' : null,
      onEmptyAction: canManage ? open : null,
      action: canManage ? AddButton(label: 'Ekle', onPressed: open) : null,
      itemBuilder: (context, owner) => ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        leading: UserAvatar(fullName: owner.fullName, radius: 21),
        title: Text(owner.fullName),
        subtitle: Text(
          [
            Formatters.phone(owner.phone),
            if (owner.userId != null) 'Hesabı bağlı',
          ].join(' · '),
        ),
        trailing: canInvite && owner.userId == null
            ? IconButton(
                tooltip: 'Uygulamaya davet et',
                icon: const Icon(Icons.mail_outline),
                onPressed: () => InviteSheet.show(context, owner: owner),
              )
            : null,
        onTap: canManage ? () => open(owner) : null,
      ),
    );
  }
}
