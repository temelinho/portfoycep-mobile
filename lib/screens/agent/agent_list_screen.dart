import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../models/agent.dart';
import '../../models/permission.dart';
import '../../providers/agents_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/office_summary_provider.dart';
import '../../providers/permission_provider.dart';
import '../../widgets/user_avatar.dart';
import '../invitation/invite_sheet.dart';
import '../shared/add_button.dart';
import '../shared/list_page.dart';
import '../shared/team_tabs.dart';

/// SCR-24.
class AgentListScreen extends StatelessWidget {
  const AgentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final agents = context.watch<AgentsProvider>();
    final canInvite =
        context.watch<PermissionProvider>().can(Permission.invitationManage) &&
        context.watch<ConnectivityProvider>().isOnline;
    final summary = context.read<OfficeSummaryProvider>();

    Future<void> invite() async {
      if (await InviteSheet.show(context)) await summary.reload();
    }

    return ListPage(
      title: 'Danışmanlar',
      list: agents,
      emptyMessage: 'Ofisinizde henüz danışman yok.',
      emptyIcon: Icons.badge_outlined,
      emptyActionLabel: canInvite ? 'Danışman davet et' : null,
      onEmptyAction: canInvite ? invite : null,
      tabs: const TeamTabs(showsInvitations: false),
      action: canInvite
          ? AddButton(label: 'Davet et', onPressed: invite)
          : null,
      onRefreshed: summary.reload,
      itemBuilder: (context, agent) => _AgentRow(
        agent: agent,
        onTap: () async {
          final isRemoved = await context.push<bool>(
            AppRoutes.agentPath(agent.id),
          );
          if (isRemoved ?? false) {
            await (agents.reload(), summary.reload()).wait;
          }
        },
      ),
    );
  }
}

class _AgentRow extends StatelessWidget {
  const _AgentRow({required this.agent, required this.onTap});

  final Agent agent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      leading: UserAvatar(
        fullName: agent.fullName,
        image: agent.avatar,
        radius: 21,
      ),
      title: Text(agent.fullName),
      subtitle: Text('${agent.openPropertyCount} açık ilan'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
