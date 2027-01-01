import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../models/agent.dart';
import '../../models/report.dart';
import '../../providers/report_provider.dart';
import '../../widgets/drag_strip.dart';
import '../../widgets/log_row.dart';
import '../../widgets/number_card.dart';
import '../../widgets/section_heading.dart';
import '../../widgets/state_view.dart';
import '../shared/signed_in_page.dart';
import 'property_chart.dart';

/// SCR-29.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final report = context.watch<ReportProvider>();

    return DetailPage(
      title: 'Raporlar',
      actions: [
        IconButton(
          tooltip: 'Yenile',
          icon: const Icon(Icons.refresh),
          onPressed: report.reload,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final period in ReportPeriod.values)
                  ChoiceChip(
                    label: Text(period.label),
                    selected: report.period == period,
                    onSelected: (_) => report.choose(period),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StateView(
              state: report.state,
              onRetry: report.reload,
              emptyMessage: '',
              builder: (context, value) =>
                  _ReportView(report: value, isOffice: report.isOffice),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportView extends StatelessWidget {
  const _ReportView({required this.report, required this.isOffice});

  final Report report;
  final bool isOffice;

  @override
  Widget build(BuildContext context) {
    final numbers = report.numbers;
    final quiet = Theme.of(context).textTheme.bodyMedium;
    const gap = SizedBox(height: AppSpacing.xl);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        NumberRow(
          cards: [
            NumberCard(
              number: report.openProperties,
              label: 'Açık ilan (şu an)',
            ),
            NumberCard(number: numbers.closed, label: 'Sonuçlanan işlem'),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        NumberRow(
          cards: [
            NumberCard(
              number: numbers.appointments,
              label: 'Tamamlanan randevu',
            ),
            NumberCard(number: numbers.offers, label: 'Gelen teklif'),
          ],
        ),
        gap,
        const SectionHeading('İlanlar, şu anki durum'),
        PropertyChart(counts: report.properties),
        if (isOffice) ...[
          gap,
          const SectionHeading('Danışmanlar'),
          if (report.agents.isEmpty)
            Text('Ofisinizde henüz danışman yok.', style: quiet)
          else
            _AgentTable(report.agents),
          gap,
          const SectionHeading('Son işlemler'),
          if (report.logs.isEmpty) Text('Henüz işlem kaydı yok.', style: quiet),
          for (final log in report.logs) LogRow(log: log, showsProperty: true),
        ],
      ],
    );
  }
}

/// FR-RPT-02
class _AgentTable extends StatelessWidget {
  const _AgentTable(this.agents);

  final List<(Agent, PeriodNumbers)> agents;

  @override
  Widget build(BuildContext context) => DragStrip(
    children: [
      DataTable(
        horizontalMargin: 0,
        columnSpacing: AppSpacing.md,
        columns: [
          const DataColumn(label: Text('Danışman')),
          for (final label in ['İlan', 'Randevu', 'Teklif', 'Kapanan'])
            DataColumn(label: Text(label), numeric: true),
        ],
        rows: [
          for (final (agent, numbers) in agents)
            DataRow(
              cells: [
                DataCell(Text(agent.fullName)),
                for (final number in [
                  agent.openPropertyCount,
                  numbers.appointments,
                  numbers.offers,
                  numbers.closed,
                ])
                  DataCell(Text('$number')),
              ],
            ),
        ],
      ),
    ],
  );
}
