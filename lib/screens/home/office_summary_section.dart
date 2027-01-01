import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../providers/office_summary_provider.dart';
import '../../widgets/error_card.dart';
import '../../widgets/number_card.dart';

/// Numbers of the office with shortcuts to their pages.
class OfficeSummarySection extends StatelessWidget {
  const OfficeSummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    final summary = context.watch<OfficeSummaryProvider>();
    if (summary.state case ViewError(:final error)) {
      return ErrorCard(message: error.message, onRetry: summary.reload);
    }
    final numbers = switch (summary.state) {
      ViewData(:final value) => value,
      _ => null,
    };

    return NumberRow(
      cards: [
        NumberCard(
          number: numbers?.agents,
          label: 'Danışman',
          onTap: () => context.go(AppRoutes.agents),
        ),
        NumberCard(
          number: numbers?.pendingInvitations,
          label: 'Bekleyen davet',
          onTap: () => context.go(AppRoutes.invitations),
        ),
      ],
    );
  }
}
