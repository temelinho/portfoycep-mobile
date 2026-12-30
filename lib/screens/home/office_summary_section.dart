import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../providers/office_summary_provider.dart';
import '../../widgets/error_card.dart';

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

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _NumberCard(
            number: numbers?.agents,
            label: 'danışman',
            onTap: () => context.go(AppRoutes.agents),
          ),
          _NumberCard(
            number: numbers?.pendingInvitations,
            label: 'bekleyen davet',
            onTap: () async {
              await context.push(AppRoutes.invitations);
              // Invitations may have been sent or cancelled there.
              await summary.reload();
            },
          ),
        ],
      ),
    );
  }
}

class _NumberCard extends StatelessWidget {
  const _NumberCard({
    required this.number,
    required this.label,
    required this.onTap,
  });

  /// Null while loading.
  final int? number;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Expanded(child: Text('${number ?? '…'} $label')),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
