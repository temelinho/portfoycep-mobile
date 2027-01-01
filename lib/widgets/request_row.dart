import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';
import '../core/theme/status_colors.dart';
import '../models/customer_request.dart';
import 'status_chip.dart';

class RequestStatusChip extends StatelessWidget {
  const RequestStatusChip(this.status, {super.key});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) => StatusChip(
    label: status.label,
    tone: switch (status) {
      RequestStatus.active => StatusTone.positive,
      RequestStatus.paused => StatusTone.pending,
      RequestStatus.closed => StatusTone.neutral,
    },
  );
}

/// What a customer looks for. Never shows who it is (FR-REQ-04).
class RequestRow extends StatelessWidget {
  const RequestRow({
    super.key,
    required this.request,
    this.showsStatus = false,
    this.trailing,
    this.onTap,
  });

  final CustomerRequest request;
  final bool showsStatus;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final content = request.content;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.control),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(content.title, style: text.titleMedium),
                    Text(content.place, style: text.bodyMedium),
                    Text(content.priceText, style: text.bodyMedium),
                    if (content.minBedrooms > 0)
                      Text(
                        'En az ${content.minBedrooms} oda',
                        style: text.bodyMedium,
                      ),
                    if (showsStatus) ...[
                      const SizedBox(height: AppSpacing.xs),
                      RequestStatusChip(request.status),
                    ],
                  ],
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
