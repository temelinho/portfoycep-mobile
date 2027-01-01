import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../providers/office_summary_provider.dart';

/// Switches between the agents and the sent invitations, with their numbers.
class TeamTabs extends StatelessWidget {
  const TeamTabs({super.key, required this.showsInvitations});

  final bool showsInvitations;

  @override
  Widget build(BuildContext context) {
    final numbers = switch (context.watch<OfficeSummaryProvider>().state) {
      ViewData(:final value) => value,
      _ => null,
    };

    return DefaultTabController(
      length: 2,
      initialIndex: showsInvitations ? 1 : 0,
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerHeight: 0,
        labelPadding: const EdgeInsets.only(right: AppSpacing.xl),
        indicatorPadding: const EdgeInsets.only(right: AppSpacing.xl),
        indicatorSize: TabBarIndicatorSize.tab,
        onTap: (index) =>
            context.go(index == 0 ? AppRoutes.agents : AppRoutes.invitations),
        tabs: [
          Tab(text: 'Aktif ${numbers?.agents ?? ''}'.trim()),
          Tab(text: 'Davetler ${numbers?.pendingInvitations ?? ''}'.trim()),
        ],
      ),
    );
  }
}
