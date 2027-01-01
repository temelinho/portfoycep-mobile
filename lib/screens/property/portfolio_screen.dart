import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../models/permission.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/permission_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../widgets/property_card.dart';
import '../shared/add_button.dart';
import '../shared/list_page.dart';

/// SCR-09 for an agent and an office owner.
class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({
    super.key,
    required this.group,
    this.isOfAgent = false,
  });

  /// The tab in the address of the page.
  final PortfolioGroup group;

  /// Opened by the office owner from the page of an agent. The tabs are then
  /// not in the address, so that the back button returns to that page.
  final bool isOfAgent;

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  @override
  void didUpdateWidget(PortfolioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.group == oldWidget.group) return;
    final portfolio = context.read<PortfolioProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) portfolio.select(widget.group);
    });
  }

  @override
  Widget build(BuildContext context) {
    final portfolio = context.watch<PortfolioProvider>();
    final canAdd =
        context.watch<PermissionProvider>().can(Permission.propertyCreate) &&
        context.watch<ConnectivityProvider>().isOnline;
    void add() => context.push(AppRoutes.newProperty);
    final group = portfolio.group;
    final isFirstTab = group == PortfolioGroup.published;

    return ListPage(
      title: widget.isOfAgent ? 'Emlakçının ilanları' : 'Portföy',
      list: portfolio,
      emptyMessage: switch (group) {
        PortfolioGroup.published => 'Yayında ilan yok.',
        PortfolioGroup.draft => 'Taslak ilan yok.',
        PortfolioGroup.passive => 'Pasif ilan yok.',
        PortfolioGroup.closed => 'Satılan veya kiralanan ilan yok.',
      },
      emptyIcon: Icons.home_work_outlined,
      emptyActionLabel: canAdd && isFirstTab ? 'İlan ekle' : null,
      onEmptyAction: canAdd && isFirstTab ? add : null,
      action: canAdd ? AddButton(label: 'İlan ekle', onPressed: add) : null,
      tabs: DefaultTabController(
        key: ValueKey(group),
        length: PortfolioGroup.values.length,
        initialIndex: group.index,
        child: TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          dividerHeight: 0,
          labelPadding: const EdgeInsets.only(right: AppSpacing.lg),
          indicatorPadding: const EdgeInsets.only(right: AppSpacing.lg),
          indicatorSize: TabBarIndicatorSize.tab,
          onTap: (index) {
            final group = PortfolioGroup.values[index];
            widget.isOfAgent
                ? portfolio.select(group)
                : context.go('${AppRoutes.portfolio}?durum=${group.id}');
          },
          tabs: [
            for (final group in PortfolioGroup.values) Tab(text: group.label),
          ],
        ),
      ),
      itemBuilder: (context, property) => PropertyCard(
        property: property,
        showsStatus: true,
        onTap: () => context.push(AppRoutes.propertyPath(property.id)),
      ),
    );
  }
}

/// SCR-09 for a property owner (FR-PRP-08).
class OwnedPropertiesScreen extends StatelessWidget {
  const OwnedPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListPage(
      title: 'Mülklerim',
      list: context.watch<OwnedPropertiesProvider>(),
      emptyMessage: 'Size bağlı bir mülk yok.',
      emptyIcon: Icons.home_work_outlined,
      itemBuilder: (context, property) => PropertyCard(
        property: property,
        showsStatus: true,
        onTap: () => context.push(AppRoutes.propertyPath(property.id)),
      ),
    );
  }
}
