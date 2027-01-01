import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/appointment.dart';
import '../../providers/appointment_detail_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../widgets/action_bar.dart';
import '../../widgets/appointment_row.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/contact_row.dart';
import '../../widgets/icon_box.dart';
import '../../widgets/link_row.dart';
import '../../widgets/reason_dialog.dart';
import '../../widgets/section_heading.dart';
import '../../widgets/state_view.dart';
import '../../widgets/user_avatar.dart';
import '../customer/customer_link.dart';
import '../shared/run_action.dart';
import '../shared/signed_in_page.dart';

/// SCR-12.
class AppointmentDetailScreen extends StatelessWidget {
  const AppointmentDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<AppointmentDetailProvider>();
    final page = switch (detail.state) {
      ViewData(:final value) => value,
      _ => null,
    };

    return DetailPage(
      title: 'Randevu',
      actions: [
        IconButton(
          tooltip: 'Yenile',
          icon: const Icon(Icons.refresh),
          onPressed: detail.isBusy ? null : detail.reload,
        ),
      ],
      bottom: page == null ? null : _Buttons.of(context, page.appointment),
      child: StateView(
        state: detail.state,
        onRetry: detail.reload,
        emptyMessage: '',
        builder: (context, page) => _AppointmentView(page: page),
      ),
    );
  }
}

class _AppointmentView extends StatelessWidget {
  const _AppointmentView({required this.page});

  final AppointmentPage page;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final appointment = page.appointment;
    const gap = SizedBox(height: AppSpacing.xl);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(
          Formatters.longDate(appointment.startAt),
          style: text.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${Formatters.hour(appointment.startAt)} – ${Formatters.hour(appointment.startAt.add(const Duration(hours: 1)))}',
          style: text.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: AppointmentStatusChip(appointment),
        ),
        if (appointment.reasonText case final reason?) ...[
          const SizedBox(height: AppSpacing.sm),
          Text('Gerekçe: $reason', style: text.bodyMedium),
        ],
        gap,
        const SectionHeading('İlan'),
        LinkRow(
          icon: Icons.home_work_outlined,
          label: appointment.propertyTitle,
          description: page.isPropertyVisible
              ? 'İlan no ${appointment.propertyId}'
              : 'İlan yayında değil',
          onTap: page.isPropertyVisible
              ? () =>
                    context.push(AppRoutes.propertyPath(appointment.propertyId))
              : null,
        ),
        gap,
        const SectionHeading('Danışman'),
        ContactRow(
          leading: UserAvatar(
            fullName: page.agent.fullName,
            image: page.agent.avatar,
            radius: 21,
          ),
          name: page.agent.fullName,
          phone: page.agent.phone,
          description: page.agent.officeName,
        ),
        if (page.contact case final contact?) ...[
          gap,
          const SectionHeading('Müşteri'),
          ContactRow(
            leading: const IconBox(Icons.person_outline),
            name: contact.name,
            phone: contact.phone,
          ),
          if (appointment.customerId case final userId?
              when context.read<AppointmentDetailProvider>().isAgentOf(
                appointment,
              ))
            CustomerLink(userId: userId, contact: contact),
        ],
        if (page.note case final note?) ...[
          gap,
          const SectionHeading('Danışman notu'),
          Text(note, style: text.bodyMedium),
        ],
      ],
    );
  }
}

/// The table of docs/05-ui-ux-guidelines.md, SCR-12.
class _Buttons extends StatelessWidget {
  const _Buttons(this.appointment, this.buttons);

  final Appointment appointment;
  final List<Widget> buttons;

  static Widget? of(BuildContext context, Appointment appointment) {
    final detail = context.read<AppointmentDetailProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final isEnabled = isOnline && !detail.isBusy;
    final isAgent = detail.isAgentOf(appointment);
    final isUpcoming = appointment.isUpcomingAt(DateTime.now());

    Widget quiet(String label, Future<void> Function() action) =>
        OutlinedButton(
          onPressed: isEnabled ? action : null,
          child: Text(label),
        );
    Widget strong(String label, Future<void> Function() action) =>
        FilledButton(onPressed: isEnabled ? action : null, child: Text(label));

    final buttons = [
      if (isAgent && appointment.status == AppointmentStatus.pending) ...[
        quiet('Reddet', () => _reject(context, detail, appointment)),
        if (isUpcoming)
          strong('Onayla', () => _approve(context, detail, appointment)),
      ] else if (isUpcoming && (isAgent || detail.isCustomerOf(appointment)))
        quiet('İptal et', () => _cancel(context, detail, appointment))
      else if (isAgent && appointment.status == AppointmentStatus.approved)
        strong('Tamamlandı yap', () => _complete(context, detail, appointment)),
    ];
    return buttons.isEmpty ? null : _Buttons(appointment, buttons);
  }

  static Future<void> _approve(
    BuildContext context,
    AppointmentDetailProvider detail,
    Appointment appointment,
  ) async {
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Randevuyu onayla',
      message:
          '${Formatters.shortDateTime(appointment.startAt)} saati sizin için '
          'dolu olacak ve müşteriye bildirilecek.',
      confirmLabel: 'Onayla',
    );
    if (!isConfirmed || !context.mounted) return;
    await runAction(
      context,
      () => detail.approve(appointment),
      done: 'Randevu onaylandı.',
    );
  }

  static Future<void> _reject(
    BuildContext context,
    AppointmentDetailProvider detail,
    Appointment appointment,
  ) async {
    final reason = await ReasonDialog.show(
      context,
      title: 'Randevuyu reddet',
      message: 'Müşteri gerekçeyi görecek.',
      confirmLabel: 'Reddet',
    );
    if (reason == null || !context.mounted) return;
    await runAction(
      context,
      () => detail.reject(appointment, reason),
      done: 'Randevu reddedildi.',
    );
  }

  static Future<void> _cancel(
    BuildContext context,
    AppointmentDetailProvider detail,
    Appointment appointment,
  ) async {
    final reason = await ReasonDialog.show(
      context,
      title: 'Randevuyu iptal et',
      message: 'Karşı taraf gerekçeyi görecek.',
      confirmLabel: 'Randevuyu iptal et',
    );
    if (reason == null || !context.mounted) return;
    await runAction(
      context,
      () => detail.cancel(appointment, reason),
      done: 'Randevu iptal edildi.',
    );
  }

  static Future<void> _complete(
    BuildContext context,
    AppointmentDetailProvider detail,
    Appointment appointment,
  ) async {
    final note = await ReasonDialog.show(
      context,
      title: 'Tamamlandı yap',
      message: 'Notu yalnızca ofisiniz görür.',
      label: 'Not (isteğe bağlı)',
      validator: Validators.optionalNote,
      confirmLabel: 'Tamamlandı yap',
    );
    if (note == null || !context.mounted) return;
    await runAction(
      context,
      () => detail.complete(appointment, note.isEmpty ? null : note),
      done: 'Randevu tamamlandı.',
    );
  }

  @override
  Widget build(BuildContext context) => ActionBar(children: buttons);
}
