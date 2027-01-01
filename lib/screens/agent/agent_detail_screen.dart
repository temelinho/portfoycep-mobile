import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/agent.dart';
import '../../models/permission.dart';
import '../../models/user_role.dart';
import '../../providers/agent_detail_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/permission_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/icon_box.dart';
import '../../widgets/link_row.dart';
import '../../widgets/state_view.dart';
import '../../widgets/user_avatar.dart';
import '../shared/signed_in_page.dart';

/// SCR-25. Closes with true when the agent was removed.
class AgentDetailScreen extends StatelessWidget {
  const AgentDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<AgentDetailProvider>();

    return SignedInPage(
      // The name on the page is its title.
      title: '',
      children: [
        StateView(
          state: detail.state,
          onRetry: detail.reload,
          emptyMessage: '',
          builder: (context, agent) => _AgentDetail(agent: agent),
        ),
      ],
    );
  }
}

class _AgentDetail extends StatelessWidget {
  const _AgentDetail({required this.agent});

  final Agent agent;

  Future<void> _remove(BuildContext context) async {
    final detail = context.read<AgentDetailProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Ofisten çıkar',
      message:
          '${agent.fullName} ofisinizden çıkarılacak ve ofis kayıtlarına '
          'erişimi hemen kesilecek.',
      confirmLabel: 'Ofisten çıkar',
      isDestructive: true,
    );
    if (!isConfirmed) return;
    try {
      await detail.remove(agent);
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text('${agent.fullName} ofisinizden çıkarıldı.')),
    );
    if (!context.mounted) return;
    // Opened directly with its address, there is no page below.
    context.canPop() ? context.pop(true) : context.go(AppRoutes.agents);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOwnAgent =
        agent.status == AgentStatus.active &&
        agent.officeId == context.watch<SessionProvider>().user?.officeId;
    final canRemove = context.watch<PermissionProvider>().can(
      Permission.agentRemove,
    );
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final hasProperties = agent.openPropertyCount > 0;
    final email = context.watch<AgentDetailProvider>().email;
    const gap = SizedBox(height: AppSpacing.lg);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: UserAvatar(
            fullName: agent.fullName,
            image: agent.avatar,
            radius: 44,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: Text(
            agent.fullName,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${UserRole.agent.label} · ${agent.openPropertyCount} açık ilan',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
        gap,
        for (final (icon, label, value) in [
          (Icons.phone_outlined, 'Telefon', Formatters.phone(agent.phone)),
          if (email != null) (Icons.mail_outlined, 'E-posta', email),
          (
            Icons.event_outlined,
            'Ofise katılma',
            Formatters.longDate(agent.joinedAt),
          ),
        ]) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: IconBox(icon),
            title: Text(value),
            subtitle: Text(label),
          ),
          const Divider(),
        ],
        if (isOwnAgent)
          LinkRow(
            icon: Icons.home_work_outlined,
            label: 'İlanları',
            description: 'Devretmek için ilanı açın',
            onTap: () => context.push(AppRoutes.agentPropertiesPath(agent.id)),
          ),
        const SizedBox(height: AppSpacing.xl),
        if (!isOwnAgent)
          const Text('Bu danışman ofisinizde değil.')
        else if (canRemove) ...[
          BusyButton(
            label: 'Ofisten çıkar',
            isBusy: context.watch<AgentDetailProvider>().isBusy,
            isDestructive: true,
            onPressed: isOnline && !hasProperties
                ? () => _remove(context)
                : null,
          ),
          // BR-04
          if (hasProperties) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(agent.handOverFirst, textAlign: TextAlign.center),
          ],
        ],
      ],
    );
  }
}
