import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../models/property.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/session_provider.dart';

/// FR-SRC-07
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => FavoriteMarkProvider(
      favorites: context.read(),
      connectivity: context.read(),
      changes: context.read(),
      userId: context.read<SessionProvider>().user!.id,
      property: property,
    ),
    child: const _Heart(),
  );
}

class _Heart extends StatelessWidget {
  const _Heart();

  @override
  Widget build(BuildContext context) {
    final mark = context.watch<FavoriteMarkProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final isFavorite = mark.isFavorite ?? false;

    return IconButton(
      tooltip: isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      color: Theme.of(context).colorScheme.primary,
      onPressed: mark.isFavorite == null || mark.isBusy || !isOnline
          ? null
          : () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await mark.toggle();
              } on AppException catch (error) {
                messenger.showSnackBar(SnackBar(content: Text(error.message)));
              }
            },
    );
  }
}
