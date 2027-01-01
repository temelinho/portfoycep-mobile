import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';

/// Number of some records, such as "4 Danışman". Opens their page.
class NumberCard extends StatelessWidget {
  const NumberCard({
    super.key,
    required this.number,
    required this.label,
    this.onTap,
  });

  /// Null while loading.
  final int? number;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      // Read as one button.
      child: MergeSemantics(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${number ?? '…'}',
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                Text(label, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cards of the same height beside each other.
class NumberRow extends StatelessWidget {
  const NumberRow({super.key, required this.cards});

  final List<NumberCard> cards;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [for (final card in cards) Expanded(child: card)],
      ),
    );
  }
}
