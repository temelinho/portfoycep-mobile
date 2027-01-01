import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/activity_log.dart';
import '../../models/offer.dart';
import '../../models/permission.dart';
import '../../models/property.dart';
import '../../models/property_details.dart';
import '../../models/user_role.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/permission_provider.dart';
import '../../providers/property_detail_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/action_bar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/contact_row.dart';
import '../../widgets/icon_box.dart';
import '../../widgets/link_row.dart';
import '../../widgets/property_status_chip.dart';
import '../../widgets/reason_dialog.dart';
import '../../widgets/section_heading.dart';
import '../../widgets/state_view.dart';
import '../../widgets/user_avatar.dart';
import '../offer/closing_text.dart';
import '../offer/offer_sheet.dart';
import '../shared/run_action.dart';
import '../shared/signed_in_page.dart';
import 'agent_picker.dart';
import 'favorite_button.dart';
import 'photo_gallery.dart';

enum _MenuAction {
  pause('Pasife al'),
  transfer('Danışmana devret'),
  delete('Taslağı sil');

  const _MenuAction(this.label);

  final String label;
}

/// SCR-07.
class PropertyDetailScreen extends StatelessWidget {
  const PropertyDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<PropertyDetailProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final page = switch (detail.state) {
      ViewData(:final value) => value,
      _ => null,
    };
    final isManaged = page != null && detail.manages(page.property);
    final isCustomer =
        context.watch<SessionProvider>().user?.role == UserRole.customer;

    return DetailPage(
      title: 'İlan',
      isWide: true,
      actions: [
        if (page != null &&
            context.watch<PermissionProvider>().can(Permission.favoriteManage))
          FavoriteButton(property: page.property),
        if (page != null && isManaged)
          _ManageMenu(
            property: page.property,
            isEnabled: isOnline && !detail.isBusy,
          ),
      ],
      bottom: switch (page) {
        PropertyPage(:final property) when isManaged => _ManageBar(
          property: property,
          isEnabled: isOnline && !detail.isBusy,
        ),
        PropertyPage(:final property, :final myOffer)
            when isCustomer && property.status == PropertyStatus.published =>
          _CustomerBar(property: property, myOffer: myOffer),
        _ => null,
      },
      child: StateView(
        state: detail.state,
        onRetry: detail.reload,
        emptyMessage: '',
        builder: (context, page) => _PropertyView(page: page),
      ),
    );
  }
}

class _CustomerBar extends StatelessWidget {
  const _CustomerBar({required this.property, required this.myOffer});

  final Property property;
  final Offer? myOffer;

  Future<void> _offer(BuildContext context) async {
    final detail = context.read<PropertyDetailProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final isSent = await OfferSheet.show(
      context,
      title: 'Teklif ver',
      listPrice: property.content.price,
      onSubmit: (amount, note) => detail.makeOffer(property, amount, note),
    );
    if (isSent) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Teklifiniz gönderildi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ActionBar(
    children: [
      if (myOffer case final offer?)
        OutlinedButton(
          onPressed: () => context.push(AppRoutes.offerPath(offer.id)),
          child: const Text('Teklifimi gör'),
        )
      else
        OutlinedButton(
          onPressed: () => _offer(context),
          child: const Text('Teklif ver'),
        ),
      FilledButton(
        onPressed: () =>
            context.push(AppRoutes.newAppointmentPath(property.id)),
        child: const Text('Randevu iste'),
      ),
    ],
  );
}

class _ManageMenu extends StatelessWidget {
  const _ManageMenu({required this.property, required this.isEnabled});

  final Property property;
  final bool isEnabled;

  Future<void> _pause(BuildContext context) async {
    final detail = context.read<PropertyDetailProvider>();
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Pasife al',
      message:
          'İlan aramalarda görünmeyecek. Mevcut randevu ve teklifler korunur, '
          'yenisi oluşturulamaz.',
      confirmLabel: 'Pasife al',
    );
    if (!isConfirmed || !context.mounted) return;
    await runAction(
      context,
      () => detail.changeStatus(property, PropertyStatus.passive),
      done: 'İlan pasife alındı.',
    );
  }

  Future<void> _transfer(BuildContext context) async {
    final detail = context.read<PropertyDetailProvider>();
    final agent = await AgentPicker.show(
      context,
      officeId: property.officeId,
      currentId: property.agentId,
    );
    if (agent == null || !context.mounted) return;
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Danışmana devret',
      message:
          'İlan ${agent.fullName} adlı danışmana geçecek. Şu anki danışmanı '
          'bu ilanı artık yönetemeyecek.',
      confirmLabel: 'Devret',
    );
    if (!isConfirmed || !context.mounted) return;
    await runAction(
      context,
      () => detail.transfer(property, agent),
      done: 'İlan ${agent.fullName} adlı danışmana devredildi.',
    );
  }

  Future<void> _delete(BuildContext context) async {
    final detail = context.read<PropertyDetailProvider>();
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Taslağı sil',
      message: 'Taslak ve fotoğrafları kalıcı olarak silinecek.',
      confirmLabel: 'Sil',
      isDestructive: true,
    );
    if (!isConfirmed || !context.mounted) return;
    final isDeleted = await runAction(
      context,
      () => detail.deleteDraft(property),
      done: 'Taslak silindi.',
    );
    if (!isDeleted || !context.mounted) return;
    context.canPop() ? context.pop() : context.go(AppRoutes.portfolio);
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<PermissionProvider>();
    final status = property.status;
    final actions = [
      if (status == PropertyStatus.published) _MenuAction.pause,
      if (status.isOpen && permissions.can(Permission.propertyTransfer))
        _MenuAction.transfer,
      if (status == PropertyStatus.draft &&
          permissions.can(Permission.propertyDelete))
        _MenuAction.delete,
    ];
    if (actions.isEmpty) return const SizedBox.shrink();

    return PopupMenuButton<_MenuAction>(
      tooltip: 'İlan işlemleri',
      enabled: isEnabled,
      onSelected: (action) => switch (action) {
        _MenuAction.pause => _pause(context),
        _MenuAction.transfer => _transfer(context),
        _MenuAction.delete => _delete(context),
      },
      itemBuilder: (_) => [
        for (final action in actions)
          PopupMenuItem(value: action, child: Text(action.label)),
      ],
    );
  }
}

/// What the agent and the office owner do most often in each status.
class _ManageBar extends StatelessWidget {
  const _ManageBar({required this.property, required this.isEnabled});

  final Property property;
  final bool isEnabled;

  Future<void> _publish(BuildContext context) {
    final detail = context.read<PropertyDetailProvider>();
    return runAction(
      context,
      () => detail.changeStatus(property, PropertyStatus.published),
      done: 'İlan yayına alındı.',
    );
  }

  Future<void> _close(BuildContext context) async {
    final detail = context.read<PropertyDetailProvider>();
    final status = property.content.transactionType.closedStatus;
    final messenger = ScaffoldMessenger.of(context);
    final String message;
    try {
      message = closingText(property, await detail.openDealsOf(property));
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
      return;
    }
    if (!context.mounted) return;
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: '${status.label} yap',
      message: message,
      confirmLabel: '${status.label} yap',
    );
    if (!isConfirmed || !context.mounted) return;
    await runAction(
      context,
      () => detail.changeStatus(property, status),
      done: 'İlan ${status.label.toLowerCase()} olarak işaretlendi.',
    );
  }

  Future<void> _reopen(BuildContext context) async {
    final detail = context.read<PropertyDetailProvider>();
    final note = await ReasonDialog.show(
      context,
      title: 'Yeniden yayına al',
      message: 'İlan yeniden yayına alınacak. Gerekçe ilan geçmişine yazılır.',
      confirmLabel: 'Yayına al',
    );
    if (note == null || !context.mounted) return;
    await runAction(
      context,
      () => detail.changeStatus(property, PropertyStatus.published, note: note),
      done: 'İlan yeniden yayına alındı.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final edit = OutlinedButton(
      onPressed: isEnabled
          ? () => context.push(AppRoutes.editPropertyPath(property.id))
          : null,
      child: const Text('Düzenle'),
    );
    Widget button(String label, VoidCallback onPressed) => FilledButton(
      onPressed: isEnabled ? onPressed : null,
      child: Text(label, textAlign: TextAlign.center),
    );

    return ActionBar(
      children: switch (property.status) {
        PropertyStatus.draft || PropertyStatus.passive => [
          edit,
          button('Yayına al', () => _publish(context)),
        ],
        PropertyStatus.published => [
          edit,
          button(
            '${property.content.transactionType.closedStatus.label} yap',
            () => _close(context),
          ),
        ],
        PropertyStatus.sold || PropertyStatus.rented => [
          button('Yeniden yayına al', () => _reopen(context)),
        ],
      },
    );
  }
}

class _PropertyView extends StatelessWidget {
  const _PropertyView({required this.page});

  final PropertyPage page;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final property = page.property;
    final content = property.content;
    const gap = SizedBox(height: AppSpacing.xl);

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = (constraints.maxWidth - AppSizes.contentMaxWidth) / 2;
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: side > 0 ? side : 0),
          children: [
            if (page.photos.isNotEmpty)
              AspectRatio(
                aspectRatio: 4 / 3,
                child: PhotoGallery(photos: page.photos),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: [
                      Text(property.priceText, style: text.headlineSmall),
                      PropertyStatusChip(property.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    header: true,
                    child: Text(content.title, style: text.titleMedium),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(property.place, style: text.bodyMedium),
                  Text(property.summary, style: text.bodyMedium),
                  Text('İlan no ${property.id}', style: text.bodySmall),
                  gap,
                  const SectionHeading('Açıklama'),
                  Text(content.description, style: text.bodyMedium),
                  if (page.featureNames.isNotEmpty) ...[
                    gap,
                    const SectionHeading('Özellikler'),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final name in page.featureNames)
                          Chip(label: Text(name)),
                      ],
                    ),
                  ],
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
                  if (page.details case final details?) ...[
                    gap,
                    const SectionHeading('Ofis bilgileri'),
                    _PrivateRows(details: details),
                    if (property.status.isOpen &&
                        context.watch<PermissionProvider>().can(
                          Permission.requestMatch,
                        ))
                      LinkRow(
                        icon: Icons.manage_search,
                        label: 'Uyan talepler',
                        description: 'Bu ilanı arayan müşterilerin ölçütleri',
                        onTap: () => context.push(
                          AppRoutes.propertyRequestsPath(property.id),
                        ),
                      ),
                  ],
                  if (page.history.isNotEmpty) ...[
                    gap,
                    const SectionHeading('İlan geçmişi'),
                    for (final log in page.history) _LogRow(log: log),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// FR-PRP-11
class _PrivateRows extends StatelessWidget {
  const _PrivateRows({required this.details});

  final PropertyDetails details;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ContactRow(
        leading: const IconBox(Icons.key_outlined),
        name: details.ownerName,
        phone: details.ownerPhone,
        description: 'Mal sahibi',
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const IconBox(Icons.place_outlined),
        title: Text(details.address),
        subtitle: const Text('Açık adres'),
      ),
      if (details.internalNote case final note?)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const IconBox(Icons.sticky_note_2_outlined),
          title: Text(note),
          subtitle: const Text('Ofis içi not'),
        ),
    ],
  );
}

/// FR-PRP-10: who, when, and the old and new value.
class _LogRow extends StatelessWidget {
  const _LogRow({required this.log});

  final ActivityLog log;

  static String _status(Object id) =>
      PropertyStatus.tryParse(id)?.label ?? '$id';

  @override
  Widget build(BuildContext context) {
    final text = switch (log) {
      ActivityLog(
        change: LoggedChange.price,
        oldValue: final int before,
        newValue: final int after,
      ) =>
        'Fiyat: ${Formatters.money(before)} → ${Formatters.money(after)}',
      ActivityLog(change: LoggedChange.agent) => 'Başka danışmana devredildi',
      _ => 'Durum: ${_status(log.oldValue)} → ${_status(log.newValue)}',
    };
    final note = log.note;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const IconBox(Icons.history),
      title: Text(text),
      subtitle: Text(
        [
          '${log.actorName} · ${Formatters.shortDateTime(log.createdAt)}',
          ?note,
        ].join('\n'),
      ),
    );
  }
}
