import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/utils/formatters.dart';
import '../../models/agent.dart';
import '../../models/permission.dart';
import '../../providers/agents_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/permission_provider.dart';
import '../../widgets/user_avatar.dart';
import '../invitation/invite_sheet.dart';
import '../shared/list_page.dart';

/// SCR-24.
class AgentListScreen extends StatelessWidget {
  const AgentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final agents = context.watch<AgentsProvider>();
    final canInvite =
        context.watch<PermissionProvider>().can(Permission.invitationManage) &&
        context.watch<ConnectivityProvider>().isOnline;
    void invite() => InviteSheet.show(context);

    return ListPage(
      title: 'Danışmanlar',
      list: agents,
      emptyMessage: 'Ofisinizde henüz danışman yok.',
      emptyIcon: Icons.badge_outlined,
      emptyActionLabel: canInvite ? 'Danışman davet et' : null,
      onEmptyAction: canInvite ? invite : null,
      actions: [
        IconButton(
          tooltip: 'Gönderilen davetler',
          icon: const Icon(Icons.outgoing_mail),
          onPressed: () => context.push(AppRoutes.invitations),
        ),
      ],
      floatingAction: canInvite
          ? FloatingActionButton.extended(
              onPressed: invite,
              icon: const Icon(Icons.person_add_alt),
              label: const Text('Davet et'),
            )
          : null,
      itemBuilder: (context, agent) => _AgentCard(
        agent: agent,
        onTap: () async {
          final isRemoved = await context.push<bool>(
            AppRoutes.agentPath(agent.id),
          );
          if (isRemoved ?? false) await agents.reload();
        },
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  const _AgentCard({required this.agent, required this.onTap});

  final Agent agent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: UserAvatar(fullName: agent.fullName, image: agent.avatar),
        title: Text(agent.fullName),
        subtitle: Text(
          '${Formatters.phone(agent.phone)}\n'
          '${agent.openPropertyCount} açık ilan',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
