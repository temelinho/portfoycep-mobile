import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../models/record_scope.dart';
import '../../providers/appointments_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/appointment_row.dart';
import '../../widgets/error_card.dart';
import '../../widgets/section_heading.dart';

/// The next appointments on the home page.
class NextAppointmentsSection extends StatelessWidget {
  const NextAppointmentsSection({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => NextAppointmentsProvider(
      appointments: context.read(),
      changes: context.read(),
      scope: RecordScope.of(context.read<SessionProvider>().user!),
    ),
    child: const _Next(),
  );
}

class _Next extends StatelessWidget {
  const _Next();

  @override
  Widget build(BuildContext context) {
    final next = context.watch<NextAppointmentsProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          'Yaklaşan randevular',
          action: TextButton(
            onPressed: () => context.go(AppRoutes.appointments),
            child: const Text('Tümü'),
          ),
        ),
        ...switch (next.state) {
          ViewLoading() => const [LinearProgressIndicator()],
          ViewError(:final error) => [
            ErrorCard(message: error.message, onRetry: next.reload),
          ],
          ViewEmpty() => [
            Text(
              'Yaklaşan randevu yok.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          ViewData(:final value) => [
            for (final appointment in value)
              AppointmentRow(
                appointment: appointment,
                onTap: () =>
                    context.push(AppRoutes.appointmentPath(appointment.id)),
              ),
          ],
        },
      ],
    );
  }
}
