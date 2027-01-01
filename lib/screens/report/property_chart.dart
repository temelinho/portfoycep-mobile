import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../models/property.dart';

/// Number of properties in each status. Every value is also written under its
/// bar (FR-RPT-01).
class PropertyChart extends StatelessWidget {
  const PropertyChart({super.key, required this.counts});

  final Map<PropertyStatus, int> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final highest = counts.values.fold(1, (a, b) => a > b ? a : b);
    const bar = Radius.circular(AppSpacing.xs);

    return Column(
      children: [
        // The numbers below say the same.
        ExcludeSemantics(
          child: SizedBox(
            height: 140,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: highest.toDouble(),
                titlesData: const FlTitlesData(show: false),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                ),
                barTouchData: const BarTouchData(enabled: false),
                barGroups: [
                  for (final (index, count) in counts.values.indexed)
                    BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: count.toDouble(),
                          width: 24,
                          color: theme.colorScheme.primary,
                          borderRadius: const BorderRadius.vertical(top: bar),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final MapEntry(key: status, value: count) in counts.entries)
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    children: [
                      Text('$count', style: text.titleMedium),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(status.label, style: text.bodySmall),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
