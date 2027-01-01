import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../models/property.dart';
import '../../providers/search_provider.dart';
import '../../widgets/error_card.dart';
import '../../widgets/property_card.dart';

/// The newest properties beside each other, with large photos.
class LatestPropertiesSection extends StatelessWidget {
  const LatestPropertiesSection({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => LatestPropertiesProvider(
      properties: context.read(),
      changes: context.read(),
    ),
    child: const _Latest(),
  );
}

class _Latest extends StatelessWidget {
  const _Latest();

  @override
  Widget build(BuildContext context) {
    final latest = context.watch<LatestPropertiesProvider>();
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text('Son eklenen ilanlar', style: text.titleMedium),
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.search),
              child: const Text('Tümü'),
            ),
          ],
        ),
        switch (latest.state) {
          ViewLoading() => const SizedBox(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(semanticsLabel: 'Yükleniyor'),
            ),
          ),
          ViewError(:final error) => ErrorCard(
            message: error.message,
            onRetry: latest.reload,
          ),
          ViewEmpty() => Text(
            'Henüz yayında ilan yok.',
            style: text.bodyMedium,
          ),
          ViewData(:final value) => ScrollConfiguration(
            // A mouse drags the strip as well.
            behavior: ScrollConfiguration.of(context)
                .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [for (final property in value) _Tile(property)],
              ),
            ),
          ),
        },
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.property);

  final Property property;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SizedBox(
      width: 220,
      child: MergeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: () => context.push(AppRoutes.propertyPath(property.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PropertyThumb(property: property, size: const Size(220, 140)),
              const SizedBox(height: AppSpacing.sm),
              Text(property.priceText, style: text.titleMedium),
              Text(
                property.content.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium,
              ),
              Text(
                '${property.summary}\n${property.place}',
                style: text.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
