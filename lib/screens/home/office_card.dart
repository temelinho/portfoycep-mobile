import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../models/permission.dart';
import '../../providers/office_provider.dart';
import '../../providers/permission_provider.dart';
import '../../widgets/error_card.dart';

/// Name and place of the user's office. Opens the form for its owner.
class OfficeCard extends StatelessWidget {
  const OfficeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final office = context.watch<OfficeProvider>();
    final canEdit = context.watch<PermissionProvider>().can(
      Permission.officeUpdate,
    );
    final place = office.place;

    return switch (office.state) {
      ViewError(:final error) => ErrorCard(
        message: error.message,
        onRetry: office.retry,
      ),
      ViewData(:final value) => Card(
        child: ListTile(
          leading: const Icon(Icons.storefront_outlined),
          title: Text(value.name),
          subtitle: place == null ? null : Text(place),
          trailing: canEdit ? const Icon(Icons.chevron_right) : null,
          onTap: canEdit ? () => context.push(AppRoutes.office) : null,
        ),
      ),
      _ => const Card(
        child: ListTile(
          leading: Icon(Icons.storefront_outlined),
          title: LinearProgressIndicator(semanticsLabel: 'Ofis yükleniyor'),
        ),
      ),
    };
  }
}
