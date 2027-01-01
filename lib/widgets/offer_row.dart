import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';
import '../core/theme/status_colors.dart';
import '../core/utils/formatters.dart';
import '../models/offer.dart';
import '../models/user_role.dart';
import 'status_chip.dart';

class OfferStatusChip extends StatelessWidget {
  const OfferStatusChip(this.status, {super.key});

  final OfferStatus status;

  @override
  Widget build(BuildContext context) => StatusChip(
    label: status.label,
    tone: switch (status) {
      OfferStatus.pending || OfferStatus.countered => StatusTone.pending,
      OfferStatus.accepted => StatusTone.closed,
      OfferStatus.rejected => StatusTone.negative,
      OfferStatus.withdrawn => StatusTone.neutral,
    },
  );
}

/// Row of an offer list.
class OfferRow extends StatelessWidget {
  const OfferRow({
    super.key,
    required this.offer,
    required this.viewer,
    required this.onTap,
  });

  final Offer offer;
  final UserRole viewer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // The list holds only offers of the viewer.
    final isTurn =
        (viewer == UserRole.agent && offer.waitsForAgent) ||
        (viewer == UserRole.customer && offer.waitsForCustomer);

    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.control),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.money(offer.amount),
                      style: text.titleMedium,
                    ),
                    Text(
                      offer.propertyTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OfferStatusChip(offer.status),
                        Text(
                          isTurn
                              ? 'Sıra sizde'
                              : Formatters.shortDateTime(offer.updatedAt),
                          style: isTurn ? text.labelLarge : text.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
