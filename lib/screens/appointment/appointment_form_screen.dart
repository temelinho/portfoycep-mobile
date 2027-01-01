import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/appointment_times.dart';
import '../../core/utils/formatters.dart';
import '../../providers/appointment_form_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../widgets/action_bar.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/drag_strip.dart';
import '../../widgets/section_heading.dart';
import '../../widgets/state_view.dart';
import '../shared/run_action.dart';
import '../shared/signed_in_page.dart';

/// SCR-13.
class AppointmentFormScreen extends StatelessWidget {
  const AppointmentFormScreen({super.key});

  Future<void> _submit(BuildContext context, AppointmentOptions options) async {
    final form = context.read<AppointmentFormProvider>();
    String? id;
    await runAction(
      context,
      () async => id = await form.submit(options.property),
      done: 'Randevu talebiniz gönderildi.',
    );
    if (id == null || !context.mounted) return;
    context.pushReplacement(AppRoutes.appointmentPath(id!));
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<AppointmentFormProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final start = form.start;

    return DetailPage(
      title: 'Randevu iste',
      bottom: switch (form.state) {
        ViewData(:final value) when start != null => ActionBar(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${Formatters.longDate(start)}, ${Formatters.hour(start)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                BusyButton(
                  label: 'Randevu iste',
                  isBusy: form.isBusy,
                  onPressed: isOnline ? () => _submit(context, value) : null,
                ),
              ],
            ),
          ],
        ),
        _ => null,
      },
      child: StateView(
        state: form.state,
        onRetry: form.reload,
        emptyMessage: '',
        builder: (context, options) => _Choices(options: options),
      ),
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.options});

  final AppointmentOptions options;

  @override
  Widget build(BuildContext context) {
    final form = context.watch<AppointmentFormProvider>();
    final text = Theme.of(context).textTheme;
    final day = form.day!;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(options.property.content.title, style: text.titleMedium),
        Text(options.property.place, style: text.bodySmall),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeading('Gün'),
        DragStrip(
          children: [
            for (final option in options.days)
              ChoiceChip(
                label: Text(
                  '${Formatters.shortDay(option).$1}\n'
                  '${Formatters.shortDay(option).$2}',
                  textAlign: TextAlign.center,
                ),
                showCheckmark: false,
                selected: option == day,
                onSelected: (_) => form.selectDay(option),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeading('Saat'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final start in AppointmentTimes.startsOf(day))
              ChoiceChip(
                label: Text(Formatters.hour(start)),
                showCheckmark: false,
                selected: start == form.start,
                onSelected: options.isOpen(start)
                    ? (_) => form.selectStart(start)
                    : null,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Randevu bir saat sürer. Kapalı saatler dolu veya çok yakın. Talebiniz '
          'danışman onaylayınca kesinleşir.',
          style: text.bodySmall,
        ),
      ],
    );
  }
}
