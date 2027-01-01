import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../models/user_role.dart';
import '../../providers/offers_provider.dart';
import '../../widgets/offer_row.dart';
import '../shared/list_page.dart';
import '../shared/two_tabs.dart';

/// SCR-14.
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key, required this.viewer});

  final UserRole viewer;

  @override
  Widget build(BuildContext context) {
    final offers = context.watch<OffersProvider>();
    final leadsToSearch = viewer == UserRole.customer && !offers.isClosed;

    return ListPage(
      title: 'Teklifler',
      list: offers,
      emptyMessage: offers.isClosed
          ? 'Sonuçlanan teklif yok.'
          : 'Açık teklif yok.',
      emptyIcon: Icons.handshake_outlined,
      emptyActionLabel: leadsToSearch ? 'İlanlara bak' : null,
      onEmptyAction: leadsToSearch ? () => context.go(AppRoutes.search) : null,
      tabs: TwoTabs(
        labels: const ('Açık', 'Sonuçlanan'),
        onChanged: (index) => offers.show(isClosed: index == 1),
      ),
      itemBuilder: (context, offer) => OfferRow(
        offer: offer,
        viewer: viewer,
        onTap: () => context.push(AppRoutes.offerPath(offer.id)),
      ),
    );
  }
}
