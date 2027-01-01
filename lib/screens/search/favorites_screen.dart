import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../models/favorite.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/icon_box.dart';
import '../../widgets/property_card.dart';
import '../shared/list_page.dart';

/// SCR-10.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Future<void> _remove(BuildContext context, Favorite favorite) async {
    final messenger = ScaffoldMessenger.of(context);
    var message = 'Favorilerden çıkarıldı.';
    try {
      await context.read<FavoritesProvider>().remove(favorite);
    } on AppException catch (error) {
      message = error.message;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;

    return ListPage(
      title: 'Favoriler',
      list: context.watch<FavoritesProvider>(),
      emptyMessage: 'Beğendiğiniz ilanlar burada görünür.',
      emptyIcon: Icons.favorite_border,
      emptyActionLabel: 'İlanlara bak',
      onEmptyAction: () => context.go(AppRoutes.search),
      itemBuilder: (context, favorite) {
        final property = favorite.property;
        return Row(
          children: [
            Expanded(
              child: property == null
                  ? ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const IconBox(Icons.home_work_outlined),
                      title: Text(favorite.propertyTitle),
                      subtitle: const Text('İlan yayında değil'),
                    )
                  : PropertyCard(
                      property: property,
                      onTap: () =>
                          context.push(AppRoutes.propertyPath(property.id)),
                    ),
            ),
            IconButton(
              tooltip: 'Favorilerden çıkar',
              icon: const Icon(Icons.favorite),
              color: Theme.of(context).colorScheme.primary,
              onPressed: isOnline ? () => _remove(context, favorite) : null,
            ),
          ],
        );
      },
    );
  }
}
