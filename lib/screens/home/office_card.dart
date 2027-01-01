import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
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
      ViewData(:final value) => _OfficeCover(
        name: value.name,
        place: place,
        onTap: canEdit ? () => context.push(AppRoutes.office) : null,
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

/// The name stands on a drawing, darkened so that it can be read on it.
class _OfficeCover extends StatelessWidget {
  const _OfficeCover({
    required this.name,
    required this.place,
    required this.onTap,
  });

  final String name;
  final String? place;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final place = this.place;

    return Card(
      child: Ink(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/apartment.webp'),
            fit: BoxFit.cover,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 180),
            alignment: Alignment.bottomLeft,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.2, 0.75],
                colors: [Color(0x000A0E27), Color(0xD90A0E27)],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: text.titleLarge?.copyWith(color: Colors.white),
                ),
                if (place != null)
                  Text(
                    place,
                    style: text.bodyMedium?.copyWith(color: Colors.white),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
