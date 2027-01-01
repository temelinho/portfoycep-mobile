import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../models/user_role.dart';
import '../../providers/appointments_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/appointment_row.dart';
import '../shared/list_page.dart';
import '../shared/two_tabs.dart';

/// SCR-11.
class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appointments = context.watch<AppointmentsProvider>();
    final isCustomer =
        context.watch<SessionProvider>().user?.role == UserRole.customer;
    final leadsToSearch = isCustomer && !appointments.isPast;

    return ListPage(
      title: 'Randevular',
      list: appointments,
      emptyMessage: appointments.isPast
          ? 'Geçmiş randevu yok.'
          : 'Yaklaşan randevunuz yok.',
      emptyIcon: Icons.event_outlined,
      emptyActionLabel: leadsToSearch ? 'İlanlara bak' : null,
      onEmptyAction: leadsToSearch ? () => context.go(AppRoutes.search) : null,
      tabs: TwoTabs(
        labels: const ('Yaklaşan', 'Geçmiş'),
        onChanged: (index) => appointments.show(isPast: index == 1),
      ),
      itemBuilder: (context, appointment) => AppointmentRow(
        appointment: appointment,
        onTap: () => context.push(AppRoutes.appointmentPath(appointment.id)),
      ),
    );
  }
}
