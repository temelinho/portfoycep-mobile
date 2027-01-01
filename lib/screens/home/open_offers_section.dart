import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../models/record_scope.dart';
import '../../models/user_role.dart';
import '../../providers/offers_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/error_card.dart';
import '../../widgets/offer_row.dart';
import '../../widgets/section_heading.dart';

/// The last open offers on the home page.
class OpenOffersSection extends StatelessWidget {
  const OpenOffersSection({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => OpenOffersProvider(
      offers: context.read(),
      changes: context.read(),
      scope: RecordScope.of(context.read<SessionProvider>().user!),
    ),
    child: const _OpenOffers(),
  );
}

class _OpenOffers extends StatelessWidget {
  const _OpenOffers();

  @override
  Widget build(BuildContext context) {
    final open = context.watch<OpenOffersProvider>();
    final viewer =
        context.watch<SessionProvider>().user?.role ?? UserRole.customer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          'Açık teklifler',
          action: TextButton(
            onPressed: () => context.go(AppRoutes.offers),
            child: const Text('Tümü'),
          ),
        ),
        ...switch (open.state) {
          ViewLoading() => const [LinearProgressIndicator()],
          ViewError(:final error) => [
            ErrorCard(message: error.message, onRetry: open.reload),
          ],
          ViewEmpty() => [
            Text(
              'Açık teklif yok.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          ViewData(:final value) => [
            for (final offer in value)
              OfferRow(
                offer: offer,
                viewer: viewer,
                onTap: () => context.push(AppRoutes.offerPath(offer.id)),
              ),
          ],
        },
      ],
    );
  }
}
