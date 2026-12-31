import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/agent.dart';
import '../../models/permission.dart';
import '../../providers/agent_detail_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/permission_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/confirm_dialog.dart';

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
      title: 'Danışman',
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
            radius: 48,
          ),
        ),
        gap,
        Text(
          agent.fullName,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        gap,
        Card(
          child: Column(
            children: [
              for (final (icon, label, value) in [
                if (email != null) (Icons.mail_outlined, 'E-posta', email),
                (
                  Icons.phone_outlined,
                  'Telefon',
                  Formatters.phone(agent.phone),
                ),
                (
                  Icons.event_outlined,
                  'Ofise katılma',
                  Formatters.longDate(agent.joinedAt),
                ),
                (
                  Icons.home_work_outlined,
                  'Açık ilan',
                  '${agent.openPropertyCount}',
                ),
              ])
                ListTile(
                  leading: Icon(icon),
                  title: Text(label),
                  subtitle: Text(value),
                ),
            ],
          ),
        ),
        gap,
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
