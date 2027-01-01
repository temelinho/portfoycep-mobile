import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/customer.dart';
import '../../models/user_role.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/customer_detail_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/appointment_row.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/contact_row.dart';
import '../../widgets/offer_row.dart';
import '../../widgets/reason_dialog.dart';
import '../../widgets/section_heading.dart';
import '../../widgets/state_view.dart';
import '../../widgets/user_avatar.dart';
import '../shared/run_action.dart';
import '../shared/signed_in_page.dart';
import 'customer_sheet.dart';

/// SCR-17.
class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<CustomerDetailProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final customer = switch (detail.state) {
      ViewData(:final value) => value.customer,
      _ => null,
    };

    return DetailPage(
      title: 'Müşteri',
      actions: [
        IconButton(
          tooltip: 'Yenile',
          icon: const Icon(Icons.refresh),
          onPressed: detail.isBusy ? null : detail.reload,
        ),
        if (customer != null && detail.manages(customer))
          IconButton(
            tooltip: 'Düzenle',
            icon: const Icon(Icons.edit_outlined),
            onPressed: isOnline
                ? () => CustomerSheet.show(context, customer: customer)
                : null,
          ),
      ],
      child: StateView(
        state: detail.state,
        onRetry: detail.reload,
        emptyMessage: '',
        builder: (context, page) => _CustomerView(page: page),
      ),
    );
  }
}

class _CustomerView extends StatelessWidget {
  const _CustomerView({required this.page});

  final CustomerPage page;

  Future<void> _addNote(BuildContext context) async {
    final detail = context.read<CustomerDetailProvider>();
    final note = await ReasonDialog.show(
      context,
      title: 'Not ekle',
      message: 'Notu siz ve ofis yöneticiniz görür, müşteri göremez.',
      confirmLabel: 'Kaydet',
      label: 'Not',
      validator: Validators.note,
    );
    if (note == null || !context.mounted) return;
    await runAction(context, () => detail.addNote(note), done: 'Not eklendi.');
  }

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<CustomerDetailProvider>();
    final customer = page.customer;
    final canWrite =
        detail.manages(customer) &&
        !detail.isBusy &&
        context.watch<ConnectivityProvider>().isOnline;
    final viewer =
        context.watch<SessionProvider>().user?.role ?? UserRole.agent;
    const gap = SizedBox(height: AppSpacing.xl);
    final quiet = Theme.of(context).textTheme.bodyMedium;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        ContactRow(
          leading: UserAvatar(fullName: customer.fullName, radius: 21),
          name: customer.fullName,
          phone: customer.phone,
          description: customer.email,
        ),
        gap,
        SectionHeading(
          'Notlar',
          action: detail.manages(customer)
              ? TextButton(
                  onPressed: canWrite ? () => _addNote(context) : null,
                  child: const Text('Not ekle'),
                )
              : null,
        ),
        if (page.notes.isEmpty) Text('Henüz not yok.', style: quiet),
        for (final note in page.notes)
          _NoteRow(note: note, canDelete: canWrite),
        gap,
        if (customer.userId == null)
          Text(
            'Bu müşteri uygulamayı kullanmıyor; randevu ve teklifleri '
            'burada görünmez.',
            style: quiet,
          )
        else ...[
          const SectionHeading('Randevular'),
          if (page.appointments.isEmpty)
            Text('Sizinle randevusu yok.', style: quiet),
          for (final appointment in page.appointments)
            AppointmentRow(
              appointment: appointment,
              onTap: () =>
                  context.push(AppRoutes.appointmentPath(appointment.id)),
            ),
          gap,
          const SectionHeading('Teklifler'),
          if (page.offers.isEmpty) Text('Teklifi yok.', style: quiet),
          for (final offer in page.offers)
            OfferRow(
              offer: offer,
              viewer: viewer,
              onTap: () => context.push(AppRoutes.offerPath(offer.id)),
            ),
        ],
      ],
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.note, required this.canDelete});

  final CustomerNote note;
  final bool canDelete;

  Future<void> _delete(BuildContext context) async {
    final detail = context.read<CustomerDetailProvider>();
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Notu sil',
      message: 'Not kalıcı olarak silinecek.',
      confirmLabel: 'Sil',
      isDestructive: true,
    );
    if (!isConfirmed || !context.mounted) return;
    await runAction(
      context,
      () => detail.deleteNote(note),
      done: 'Not silindi.',
    );
  }

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(note.text),
    subtitle: Text(Formatters.shortDateTime(note.createdAt)),
    trailing: canDelete
        ? IconButton(
            tooltip: 'Notu sil',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          )
        : null,
  );
}
