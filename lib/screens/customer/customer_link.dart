import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../models/appointment.dart' show CustomerContact;
import '../../providers/connectivity_provider.dart';
import '../../providers/customer_link_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/link_row.dart';
import '../shared/run_action.dart';

/// Row that adds the sender of an appointment or an offer to the customers
/// of the agent, or opens their record (FR-CRM-02).
class CustomerLink extends StatelessWidget {
  const CustomerLink({super.key, required this.userId, required this.contact});

  final String userId;
  final CustomerContact contact;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => CustomerLinkProvider(
      customers: context.read(),
      connectivity: context.read(),
      changes: context.read(),
      agent: context.read<SessionProvider>().user!,
      userId: userId,
    ),
    child: _CustomerLink(contact),
  );
}

class _CustomerLink extends StatelessWidget {
  const _CustomerLink(this.contact);

  final CustomerContact contact;

  @override
  Widget build(BuildContext context) {
    final link = context.watch<CustomerLinkProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;

    return switch (link.isAdded) {
      null => const SizedBox.shrink(),
      true => LinkRow(
        icon: Icons.contact_page_outlined,
        label: 'Müşteri kaydını aç',
        onTap: () => context.push(AppRoutes.customerPath(link.customerId)),
      ),
      false => LinkRow(
        icon: Icons.person_add_alt,
        label: 'Müşterilerime ekle',
        onTap: isOnline && !link.isBusy
            ? () => runAction(
                context,
                () => link.add(contact),
                done: '${contact.name} müşterilerinize eklendi.',
              )
            : null,
      ),
    };
  }
}
