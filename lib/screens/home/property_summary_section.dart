import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../models/permission.dart';
import '../../models/property.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/permission_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/property_counts_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/error_card.dart';
import '../../widgets/number_card.dart';

/// Numbers of the open properties; each opens its tab of the portfolio.
class PropertySummarySection extends StatelessWidget {
  const PropertySummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    final canAdd =
        context.watch<PermissionProvider>().can(Permission.propertyCreate) &&
        context.watch<ConnectivityProvider>().isOnline;

    return ChangeNotifierProvider(
      create: (context) => PropertyCountsProvider(
        properties: context.read(),
        changes: context.read(),
        scope: context.read<SessionProvider>().scope,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('İlanlar', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          const _Numbers(),
          if (canAdd) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () => context.push(AppRoutes.newProperty),
              icon: const Icon(Icons.add),
              label: const Text('İlan ekle'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers();

  @override
  Widget build(BuildContext context) {
    final counts = context.watch<PropertyCountsProvider>();
    if (counts.state case ViewError(:final error)) {
      return ErrorCard(message: error.message, onRetry: counts.reload);
    }
    final numbers = switch (counts.state) {
      ViewData(:final value) => value,
      _ => const <PropertyStatus, int>{},
    };
    return NumberRow(
      cards: [
        for (final group in const [
          PortfolioGroup.published,
          PortfolioGroup.draft,
          PortfolioGroup.passive,
        ])
          NumberCard(
            number: numbers[group.statuses.single],
            label: group.label,
            onTap: () => context.go('${AppRoutes.portfolio}?durum=${group.id}'),
          ),
      ],
    );
  }
}
