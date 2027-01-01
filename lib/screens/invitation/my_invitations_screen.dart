import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/account_type.dart';
import '../../models/invitation.dart';
import '../../models/user_role.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/received_invitations_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_view.dart';
import '../shared/email_verification_section.dart';
import '../shared/signed_in_page.dart';

/// SCR-27.
class MyInvitationsScreen extends StatefulWidget {
  const MyInvitationsScreen({super.key});

  @override
  State<MyInvitationsScreen> createState() => _MyInvitationsScreenState();
}

class _MyInvitationsScreenState extends State<MyInvitationsScreen> {
  @override
  void initState() {
    super.initState();
    // The list may be older than this visit.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_refresh()));
  }

  Future<void> _refresh() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ReceivedInvitationsProvider>().refresh();
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _accept(Invitation invitation, UserRole role) => _answer(
    title: 'Daveti kabul et',
    message: _resultOf(invitation, role),
    confirmLabel: 'Kabul et',
    done: '${invitation.officeName} davetini kabul ettiniz.',
    action: (received) => received.accept(invitation),
    // The role changed, so the home page did as well.
    opensHome: role == UserRole.customer,
  );

  Future<void> _reject(Invitation invitation) => _answer(
    title: 'Daveti reddet',
    message:
        '${invitation.officeName} yeni bir davet göndermeden bu ofise '
        'katılamazsınız.',
    confirmLabel: 'Daveti reddet',
    isDestructive: true,
    done: 'Davet reddedildi.',
    action: (received) => received.reject(invitation),
  );

  static String _resultOf(Invitation invitation, UserRole role) {
    final office = invitation.officeName;
    if (invitation.role == UserRole.agent) {
      return '$office ofisinde emlak danışmanı olacaksınız.';
    }
    if (role == UserRole.propertyOwner) {
      return '$office ofisindeki mülkleriniz de listenize eklenecek.';
    }
    return '$office ofisindeki mülklerinizi takip edeceksiniz. Hesabınız mal '
        'sahibi hesabı olacak ve müşteri hesabına geri dönmeyecek.';
  }

  Future<void> _answer({
    required String title,
    required String message,
    required String confirmLabel,
    required String done,
    required Future<void> Function(ReceivedInvitationsProvider received) action,
    bool isDestructive = false,
    bool opensHome = false,
  }) async {
    final received = context.read<ReceivedInvitationsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      isDestructive: isDestructive,
    );
    if (!isConfirmed) return;
    try {
      await action(received);
      messenger.showSnackBar(SnackBar(content: Text(done)));
      if (opensHome && mounted) context.go(AppRoutes.home);
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>().state;
    // For a moment while the session ends, before the router reacts.
    if (session is! SessionSignedIn) return const Scaffold();
    final SessionSignedIn(:account, :user) = session;
    final received = context.watch<ReceivedInvitationsProvider>();
    final isOpen =
        context.watch<ConnectivityProvider>().isOnline && !received.isBusy;

    return SignedInPage(
      title: 'Gelen davetler',
      actions: [
        if (account.emailVerified)
          IconButton(
            tooltip: 'Yenile',
            icon: const Icon(Icons.refresh),
            onPressed: received.reload,
          ),
      ],
      children: [
        // K19: Nobody learns who invited an address that is not theirs.
        if (!account.emailVerified) ...[
          EmailVerificationSection(account: account),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Davetleri görebilmek için önce e-posta adresinizi doğrulayın.',
          ),
        ] else
          StateView(
            state: received.state,
            onRetry: received.reload,
            emptyMessage: 'Size gelen davet yok.',
            emptyIcon: Icons.mail_outline,
            builder: (context, invitations) => Column(
              spacing: AppSpacing.md,
              children: [
                for (final invitation in invitations)
                  _InvitationCard(
                    invitation: invitation,
                    accountType: user.accountType,
                    onAccept: isOpen
                        ? () => _accept(invitation, user.role)
                        : null,
                    onReject: isOpen ? () => _reject(invitation) : null,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
    required this.invitation,
    required this.accountType,
    required this.onAccept,
    required this.onReject,
  });

  final Invitation invitation;

  /// The type of the invited account.
  final AccountType accountType;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // BR-03
    final canAccept = accountType.canBecome(invitation.role);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(invitation.officeName, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('Önerilen rol: ${invitation.role.label}'),
            Text(
              Formatters.shortDateTime(invitation.createdAt),
              style: theme.textTheme.bodySmall,
            ),
            if (!canAccept) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                invitation.role == UserRole.agent
                    ? 'Bu davet danışman hesabı içindir.'
                    : 'Bu davet müşteri hesabı içindir.',
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: AppSpacing.sm,
              children: [
                TextButton(onPressed: onReject, child: const Text('Reddet')),
                FilledButton(
                  onPressed: canAccept ? onAccept : null,
                  child: const Text('Kabul et'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
