import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/offer.dart';
import '../../models/property.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/offer_detail_provider.dart';
import '../../widgets/action_bar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/contact_row.dart';
import '../../widgets/icon_box.dart';
import '../../widgets/link_row.dart';
import '../../widgets/offer_row.dart';
import '../../widgets/reason_dialog.dart';
import '../../widgets/section_heading.dart';
import '../../widgets/state_view.dart';
import '../../widgets/user_avatar.dart';
import '../customer/customer_link.dart';
import '../shared/run_action.dart';
import '../shared/signed_in_page.dart';
import 'closing_text.dart';
import 'offer_sheet.dart';

/// SCR-15.
class OfferDetailScreen extends StatelessWidget {
  const OfferDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<OfferDetailProvider>();
    final page = switch (detail.state) {
      ViewData(:final value) => value,
      _ => null,
    };

    return DetailPage(
      title: 'Teklif',
      actions: [
        IconButton(
          tooltip: 'Yenile',
          icon: const Icon(Icons.refresh),
          onPressed: detail.isBusy ? null : detail.reload,
        ),
        if (page != null) _MoreMenu(page: page),
      ],
      bottom: page == null ? null : _Buttons.of(context, page),
      child: StateView(
        state: detail.state,
        onRetry: detail.reload,
        emptyMessage: '',
        builder: (context, page) => _OfferView(page: page),
      ),
    );
  }
}

class _OfferView extends StatelessWidget {
  const _OfferView({required this.page});

  final OfferPage page;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final detail = context.watch<OfferDetailProvider>();
    final offer = page.offer;
    const gap = SizedBox(height: AppSpacing.xl);

    final hint = switch (offer.status) {
      _ when detail.isTurnOf(offer) => 'Sıra sizde.',
      _ when page.isCounterApproved => 'Danışmanın son onayı bekleniyor.',
      OfferStatus.pending => 'Danışmanın yanıtı bekleniyor.',
      OfferStatus.countered => 'Müşterinin yanıtı bekleniyor.',
      OfferStatus.rejected when offer.isClosedWithProperty =>
        'İlan kapandığı için reddedildi.',
      _ => null,
    };

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(Formatters.money(offer.amount), style: text.headlineSmall),
        Text(
          'İlan fiyatı ${Formatters.money(offer.listPrice)}',
          style: text.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OfferStatusChip(offer.status),
            if (hint != null) Text(hint, style: text.titleSmall),
          ],
        ),
        gap,
        const SectionHeading('İlan'),
        LinkRow(
          icon: Icons.home_work_outlined,
          label: offer.propertyTitle,
          description: page.property == null
              ? 'İlan yayında değil'
              : 'İlan no ${offer.propertyId}',
          onTap: page.property == null
              ? null
              : () => context.push(AppRoutes.propertyPath(offer.propertyId)),
        ),
        gap,
        const SectionHeading('Geçmiş'),
        for (final event in page.history) _EventRow(event),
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
          if (detail.isAgentOf(offer))
            CustomerLink(userId: offer.customerId, contact: contact),
        ],
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow(this.event);

  final OfferEvent event;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: IconBox(switch (event.action) {
      OfferAction.offer => Icons.payments_outlined,
      OfferAction.counter => Icons.swap_horiz,
      OfferAction.approveCounter => Icons.thumb_up_outlined,
      OfferAction.accept => Icons.check_circle_outline,
      OfferAction.reject => Icons.cancel_outlined,
      OfferAction.withdraw => Icons.undo,
    }),
    title: Text(event.action.label),
    subtitle: Text(
      [
        '${Formatters.money(event.amount)} · '
            '${Formatters.shortDateTime(event.createdAt)}',
        ?event.note,
      ].join('\n'),
    ),
  );
}

/// The less frequent steps, so that the bar holds at most two buttons.
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.page});

  final OfferPage page;

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<OfferDetailProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final offer = page.offer;
    final canWithdraw = offer.status.isOpen && detail.isCustomerOf(offer);
    final canReject = offer.status.isOpen && detail.isAgentOf(offer);
    if (!canWithdraw && !canReject) return const SizedBox.shrink();

    return PopupMenuButton<void>(
      tooltip: 'Diğer işlemler',
      enabled: isOnline && !detail.isBusy,
      itemBuilder: (_) => [
        if (canWithdraw)
          PopupMenuItem(
            onTap: () => _withdraw(context, detail, offer),
            child: const Text('Teklifi geri çek'),
          ),
        if (canReject)
          PopupMenuItem(
            onTap: () => _reject(context, detail, offer),
            child: const Text('Teklifi reddet'),
          ),
      ],
    );
  }

  static Future<void> _withdraw(
    BuildContext context,
    OfferDetailProvider detail,
    Offer offer,
  ) async {
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Teklifi geri çek',
      message: 'İlan yayında kaldıkça yeniden teklif verebilirsiniz.',
      confirmLabel: 'Geri çek',
      isDestructive: true,
    );
    if (!isConfirmed || !context.mounted) return;
    await runAction(
      context,
      () => detail.move(offer, OfferAction.withdraw),
      done: 'Teklif geri çekildi.',
    );
  }

  static Future<void> _reject(
    BuildContext context,
    OfferDetailProvider detail,
    Offer offer,
  ) async {
    final reason = await ReasonDialog.show(
      context,
      title: 'Teklifi reddet',
      message: 'Müşteri ve mal sahibi gerekçeyi görecek.',
      confirmLabel: 'Reddet',
    );
    if (reason == null || !context.mounted) return;
    await runAction(
      context,
      () => detail.move(offer, OfferAction.reject, note: reason),
      done: 'Teklif reddedildi.',
    );
  }
}

/// The table of docs/05-ui-ux-guidelines.md, SCR-15.
class _Buttons extends StatelessWidget {
  const _Buttons._(this.buttons);

  final List<Widget> buttons;

  static Widget? of(BuildContext context, OfferPage page) {
    final detail = context.read<OfferDetailProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final offer = page.offer;
    if (!detail.isTurnOf(offer)) return null;
    final isEnabled = isOnline && !detail.isBusy;
    final property = page.property;
    final isPublished = property?.status == PropertyStatus.published;

    Future<void> ask(String title, OfferAction action, String done) async {
      final messenger = ScaffoldMessenger.of(context);
      final isSent = await OfferSheet.show(
        context,
        title: title,
        listPrice: offer.listPrice,
        currentAmount: offer.amount,
        onSubmit: (amount, note) =>
            detail.move(offer, action, amount: amount, note: note),
      );
      if (isSent) messenger.showSnackBar(SnackBar(content: Text(done)));
    }

    return _Buttons._(
      detail.isAgentOf(offer)
          ? [
              OutlinedButton(
                onPressed: isEnabled
                    ? () => ask(
                        'Karşı teklif ver',
                        OfferAction.counter,
                        'Karşı teklif gönderildi.',
                      )
                    : null,
                child: const Text('Karşı teklif'),
              ),
              FilledButton(
                onPressed: isEnabled && property != null && isPublished
                    ? () => _accept(context, detail, offer, property)
                    : null,
                // BR-14
                child: Text(
                  isPublished ? 'Kabul et' : 'İlan yayında değil',
                  textAlign: TextAlign.center,
                ),
              ),
            ]
          : [
              OutlinedButton(
                onPressed: isEnabled
                    ? () => ask(
                        'Yeni tutar öner',
                        OfferAction.offer,
                        'Yeni tutar gönderildi.',
                      )
                    : null,
                child: const Text('Yeni tutar öner'),
              ),
              FilledButton(
                onPressed: isEnabled
                    ? () => _approve(context, detail, offer)
                    : null,
                child: const Text('Onayla'),
              ),
            ],
    );
  }

  static Future<void> _approve(
    BuildContext context,
    OfferDetailProvider detail,
    Offer offer,
  ) async {
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Karşı teklifi onayla',
      message:
          'Teklifiniz ${Formatters.money(offer.amount)} olacak. Satış, '
          'danışmanın son onayıyla kesinleşir.',
      confirmLabel: 'Onayla',
    );
    if (!isConfirmed || !context.mounted) return;
    await runAction(
      context,
      () => detail.move(offer, OfferAction.approveCounter),
      done: 'Karşı teklif onaylandı.',
    );
  }

  static Future<void> _accept(
    BuildContext context,
    OfferDetailProvider detail,
    Offer offer,
    Property property,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final String message;
    try {
      message = closingText(property, await detail.othersOf(property));
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
      return;
    }
    if (!context.mounted) return;
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Teklifi kabul et',
      message: '${Formatters.money(offer.amount)} kabul edilecek. $message',
      confirmLabel: 'Kabul et',
    );
    if (!isConfirmed || !context.mounted) return;
    await runAction(
      context,
      () => detail.accept(offer, property),
      done: 'Teklif kabul edildi.',
    );
  }

  @override
  Widget build(BuildContext context) => ActionBar(children: buttons);
}
