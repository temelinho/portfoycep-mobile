import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/activity_log.dart';
import '../../models/agent.dart';
import '../../models/permission.dart';
import '../../models/property.dart';
import '../../models/property_details.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/permission_provider.dart';
import '../../providers/property_detail_provider.dart';
import '../../widgets/action_bar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/icon_box.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/page_bar.dart';
import '../../widgets/property_status_chip.dart';
import '../../widgets/reason_dialog.dart';
import '../../widgets/state_view.dart';
import '../../widgets/user_avatar.dart';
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

    return Scaffold(
      appBar: PageBar(
        title: const Text('İlan'),
        actions: [
          if (page != null &&
              context.watch<PermissionProvider>().can(
                Permission.favoriteManage,
              ))
            FavoriteButton(property: page.property),
          if (page != null && isManaged)
            _ManageMenu(
              property: page.property,
              isEnabled: isOnline && !detail.isBusy,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!isOnline) const OfflineBanner(),
            Expanded(
              child: StateView(
                state: detail.state,
                onRetry: detail.reload,
                emptyMessage: '',
                builder: (context, page) => _PropertyView(page: page),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: page != null && isManaged
          ? _ManageBar(
              property: page.property,
              isEnabled: isOnline && !detail.isBusy,
            )
          : null,
    );
  }
}

/// Runs [action] and shows [done] or the error.
Future<bool> _run(
  BuildContext context,
  Future<void> Function() action,
  String done,
) async {
  final messenger = ScaffoldMessenger.of(context);
  String message;
  var isDone = false;
  try {
    await action();
    isDone = true;
    message = done;
  } on AppException catch (error) {
    message = error.message;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
  return isDone;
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
    await _run(
      context,
      () => detail.changeStatus(property, PropertyStatus.passive),
      'İlan pasife alındı.',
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
    await _run(
      context,
      () => detail.transfer(property, agent),
      'İlan ${agent.fullName} adlı danışmana devredildi.',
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
    final isDeleted = await _run(
      context,
      () => detail.deleteDraft(property),
      'Taslak silindi.',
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
    return _run(
      context,
      () => detail.changeStatus(property, PropertyStatus.published),
      'İlan yayına alındı.',
    );
  }

  Future<void> _close(BuildContext context) async {
    final detail = context.read<PropertyDetailProvider>();
    final status = property.content.transactionType.closedStatus;
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: '${status.label} yap',
      message:
          'İlan ${status.label.toLowerCase()} olacak ve yayından kalkacak.',
      confirmLabel: '${status.label} yap',
    );
    if (!isConfirmed || !context.mounted) return;
    await _run(
      context,
      () => detail.changeStatus(property, status),
      'İlan ${status.label.toLowerCase()} olarak işaretlendi.',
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
    await _run(
      context,
      () => detail.changeStatus(property, PropertyStatus.published, note: note),
      'İlan yeniden yayına alındı.',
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
                  _Heading('Açıklama'),
                  Text(content.description, style: text.bodyMedium),
                  if (page.featureNames.isNotEmpty) ...[
                    gap,
                    _Heading('Özellikler'),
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
                  _Heading('Danışman'),
                  _AgentRow(agent: page.agent),
                  if (page.details case final details?) ...[
                    gap,
                    _Heading('Ofis bilgileri'),
                    _PrivateRows(details: details),
                  ],
                  if (page.history.isNotEmpty) ...[
                    gap,
                    _Heading('İlan geçmişi'),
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

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

class _AgentRow extends StatelessWidget {
  const _AgentRow({required this.agent});

  final Agent agent;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: UserAvatar(
      fullName: agent.fullName,
      image: agent.avatar,
      radius: 21,
    ),
    title: Text(agent.fullName),
    subtitle: Text('${agent.officeName}\n${Formatters.phone(agent.phone)}'),
    trailing: _CopyButton(value: agent.phone),
  );
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Telefonu kopyala',
    icon: const Icon(Icons.copy_outlined),
    onPressed: () async {
      final messenger = ScaffoldMessenger.of(context);
      await Clipboard.setData(ClipboardData(text: value));
      messenger.showSnackBar(
        const SnackBar(content: Text('Telefon numarası kopyalandı.')),
      );
    },
  );
}

/// FR-PRP-11
class _PrivateRows extends StatelessWidget {
  const _PrivateRows({required this.details});

  final PropertyDetails details;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const IconBox(Icons.key_outlined),
        title: Text(details.ownerName),
        subtitle: Text('Mal sahibi · ${Formatters.phone(details.ownerPhone)}'),
        trailing: _CopyButton(value: details.ownerPhone),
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
