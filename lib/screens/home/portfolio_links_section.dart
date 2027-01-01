import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../models/permission.dart';
import '../../providers/permission_provider.dart';
import '../../widgets/link_row.dart';

/// Records that are not in the bottom menu (K42).
class PortfolioLinksSection extends StatelessWidget {
  const PortfolioLinksSection({super.key});

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<PermissionProvider>();
    final links = [
      if (permissions.can(Permission.customerRead))
        LinkRow(
          icon: Icons.people_outline,
          label: 'Müşteriler',
          description: 'Kayıtlar, notlar ve geçmiş',
          onTap: () => context.push(AppRoutes.customers),
        ),
      if (permissions.can(Permission.ownerManage))
        LinkRow(
          icon: Icons.key_outlined,
          label: 'Mal sahipleri',
          description: 'İlanlarınızın sahipleri',
          onTap: () => context.push(AppRoutes.owners),
        ),
      if (permissions.can(Permission.reportView))
        LinkRow(
          icon: Icons.bar_chart,
          label: 'Raporlar',
          description: 'İlan, randevu, teklif ve satış sayıları',
          onTap: () => context.push(AppRoutes.reports),
        ),
    ];
    if (links.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Kayıtlar', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        ...links,
      ],
    );
  }
}
