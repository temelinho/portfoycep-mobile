import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/property_card.dart';
import '../../widgets/request_row.dart';
import '../shared/list_page.dart';

/// SCR-21.
class RequestMatchesScreen extends StatelessWidget {
  const RequestMatchesScreen({super.key});

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Uyan ilanlar',
    list: context.watch<RequestMatchesProvider>(),
    emptyMessage:
        'Bu talebe uyan ilan şu an yok. Talep etkinken yeni ilan çıkınca '
        'bildirim alırsınız.',
    emptyIcon: Icons.search_off,
    itemBuilder: (context, property) => PropertyCard(
      property: property,
      onTap: () => context.push(AppRoutes.propertyPath(property.id)),
    ),
  );
}

/// SCR-22.
class PropertyRequestsScreen extends StatelessWidget {
  const PropertyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Uyan talepler',
    list: context.watch<PropertyRequestsProvider>(),
    emptyMessage: 'Bu ilana uyan etkin talep yok.',
    emptyIcon: Icons.manage_search,
    itemBuilder: (context, request) => RequestRow(request: request),
  );
}
