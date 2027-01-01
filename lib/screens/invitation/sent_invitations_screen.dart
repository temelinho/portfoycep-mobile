import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/status_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/invitation.dart';
import '../../models/permission.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/office_summary_provider.dart';
import '../../providers/permission_provider.dart';
import '../../providers/sent_invitations_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/status_chip.dart';
import '../shared/add_button.dart';
import '../shared/list_page.dart';
import '../shared/team_tabs.dart';
import 'invite_sheet.dart';
import 'mail_result_message.dart';

/// SCR-26.
class SentInvitationsScreen extends StatelessWidget {
  const SentInvitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sent = context.watch<SentInvitationsProvider>();
    final canInvite =
        context.watch<PermissionProvider>().can(Permission.invitationManage) &&
        context.watch<ConnectivityProvider>().isOnline;

    final summary = context.read<OfficeSummaryProvider>();

    Future<void> invite() async {
      if (!await InviteSheet.show(context)) return;
      sent.show(isPending: true);
      await (sent.list.reload(), summary.reload()).wait;
    }

    return ListPage(
      title: 'Danışmanlar',
      list: sent.list,
      emptyMessage: sent.isPending
          ? 'Bekleyen davet yok.'
          : 'Sonuçlanan davet yok.',
      emptyIcon: Icons.mail_outline,
      emptyActionLabel: sent.isPending && canInvite ? 'Davet oluştur' : null,
      onEmptyAction: sent.isPending && canInvite ? invite : null,
      tabs: const TeamTabs(showsInvitations: true),
      action: canInvite
          ? AddButton(label: 'Davet et', onPressed: invite)
          : null,
      onRefreshed: summary.reload,
      filter: Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final (isPending, label) in const [
            (true, 'Bekleyen'),
            (false, 'Sonuçlanan'),
          ])
            ChoiceChip(
              label: Text(label),
              showCheckmark: false,
              selected: isPending == sent.isPending,
              onSelected: sent.isBusy
                  ? null
                  : (_) => sent.show(isPending: isPending),
            ),
        ],
      ),
      itemBuilder: (context, invitation) => _InvitationRow(
        invitation: invitation,
        canChange: canInvite && !sent.isBusy,
      ),
    );
  }
}

class _InvitationRow extends StatelessWidget {
  const _InvitationRow({required this.invitation, required this.canChange});

  final Invitation invitation;
  final bool canChange;

  Future<void> _cancel(BuildContext context) => _run(
    context,
    title: 'Daveti iptal et',
    message: '${invitation.email} bu daveti artık göremeyecek.',
    confirmLabel: 'Daveti iptal et',
    isDestructive: true,
    action: (sent) async {
      await sent.cancel(invitation);
      return 'Davet iptal edildi.';
    },
  );

  Future<void> _sendAgain(BuildContext context) => _run(
    context,
    title: 'Yeniden davet et',
    message:
        '${invitation.email} adresine aynı rolle yeni bir davet '
        'oluşturulacak.',
    confirmLabel: 'Yeniden davet et',
    action: (sent) async {
      final result = await sent.sendAgain(invitation);
      return result.message(fallback: 'Davet yeniden oluşturuldu.');
    },
  );

  /// [action] returns the message to show.
  Future<void> _run(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required Future<String> Function(SentInvitationsProvider sent) action,
    bool isDestructive = false,
  }) async {
    final sent = context.read<SentInvitationsProvider>();
    final summary = context.read<OfficeSummaryProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      isDestructive: isDestructive,
    );
    if (!isConfirmed) return;
    String result;
    try {
      result = await action(sent);
    } on AppException catch (error) {
      result = error.message;
    }
    messenger.showSnackBar(SnackBar(content: Text(result)));
    await summary.reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = invitation.status;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(invitation.email, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${invitation.role.label} · '
            '${Formatters.shortDateTime(invitation.createdAt)}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              StatusChip(
                label: status.label,
                tone: switch (status) {
                  InvitationStatus.pending => StatusTone.pending,
                  InvitationStatus.accepted => StatusTone.positive,
                  InvitationStatus.rejected ||
                  InvitationStatus.cancelled => StatusTone.negative,
                },
              ),
              if (status == InvitationStatus.pending)
                TextButton(
                  onPressed: canChange ? () => _cancel(context) : null,
                  child: const Text('İptal et'),
                )
              else if (status != InvitationStatus.accepted)
                TextButton(
                  onPressed: canChange ? () => _sendAgain(context) : null,
                  child: const Text('Yeniden davet et'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
