import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../models/agent.dart';
import '../../providers/agents_provider.dart';
import '../../widgets/paged_list_view.dart';
import '../../widgets/state_view.dart';
import '../../widgets/user_avatar.dart';

/// Chooses the new agent of a property (FR-PRP-09).
class AgentPicker extends StatelessWidget {
  const AgentPicker._({required this.currentId});

  /// This agent cannot be chosen.
  final String currentId;

  static Future<Agent?> show(
    BuildContext context, {
    required String officeId,
    required String currentId,
  }) => showModalBottomSheet<Agent>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ChangeNotifierProvider(
      create: (context) =>
          AgentsProvider(agents: context.read(), officeId: officeId),
      child: AgentPicker._(currentId: currentId),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final agents = context.watch<AgentsProvider>();

    return FractionallySizedBox(
      heightFactor: 0.75,
      child: Column(
        children: [
          Text('Yeni danışman', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: StateView(
              state: agents.state,
              onRetry: agents.reload,
              emptyMessage: 'Ofisinizde henüz danışman yok.',
              builder: (context, items) => PagedListView(
                items: items,
                hasMore: agents.hasMore,
                onLoadMore: agents.loadMore,
                moreError: agents.moreError,
                onRefresh: agents.reload,
                itemBuilder: (context, agent) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  enabled: agent.id != currentId,
                  leading: UserAvatar(
                    fullName: agent.fullName,
                    image: agent.avatar,
                    radius: 21,
                  ),
                  title: Text(agent.fullName),
                  subtitle: Text(
                    agent.id == currentId
                        ? 'İlanın şu anki danışmanı'
                        : '${agent.openPropertyCount} açık ilan',
                  ),
                  onTap: () => Navigator.of(context).pop(agent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
