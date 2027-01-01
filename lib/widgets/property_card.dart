import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';
import '../models/property.dart';
import 'property_status_chip.dart';

/// Row of a property list, with its cover on the left.
class PropertyCard extends StatelessWidget {
  const PropertyCard({
    super.key,
    required this.property,
    required this.onTap,
    this.showsStatus = false,
  });

  final Property property;
  final VoidCallback onTap;

  /// Lists of published properties only do not repeat the status.
  final bool showsStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;

    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.control),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PropertyThumb(property: property),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(property.priceText, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      property.content.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${property.place}\n${property.summary}',
                      style: text.bodySmall,
                    ),
                    if (showsStatus) ...[
                      const SizedBox(height: AppSpacing.sm),
                      PropertyStatusChip(property.status),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small copy of the cover, or an icon without photos.
class PropertyThumb extends StatelessWidget {
  const PropertyThumb({
    super.key,
    required this.property,
    this.size = const Size.square(92),
  });

  final Property property;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.primaryContainer,
      child: Icon(Icons.home_work_outlined, color: colors.onPrimaryContainer),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: SizedBox.fromSize(
        size: size,
        child: switch (property.coverThumb) {
          final image? => Image.memory(
            image,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => placeholder,
          ),
          null => placeholder,
        },
      ),
    );
  }
}
