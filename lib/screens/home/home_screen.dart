import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/state/view_state.dart';
import '../../models/account_type.dart';
import '../../models/permission.dart';
import '../../models/user_role.dart';
import '../../providers/permission_provider.dart';
import '../../providers/received_invitations_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../../widgets/error_card.dart';
import '../../widgets/user_avatar.dart';
import '../shared/email_verification_section.dart';
import '../shared/signed_in_page.dart';
import 'found_office_card.dart';
import 'invitation_band.dart';
import 'office_card.dart';
import 'office_summary_section.dart';
import 'waiting_for_invitation_card.dart';

/// SCR-05.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.isAccessDenied = false});

  /// Opened instead of a page that the role may not see.
  final bool isAccessDenied;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _reportDeniedAccess();
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isAccessDenied) _reportDeniedAccess();
  }

  void _reportDeniedAccess() {
    if (!widget.isAccessDenied) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu sayfaya erişiminiz yok.')),
      );
      // Removes the mark from the address, so that it is shown only once.
      context.go(AppRoutes.home);
    });
  }

  void _openProfile() => context.push(AppRoutes.profile);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SessionProvider>().state;
    // For a moment while the session ends, before the router reacts.
    if (state is! SessionSignedIn) return const Scaffold();
    final SessionSignedIn(:account, :user) = state;
    final permissions = context.watch<PermissionProvider>();
    final invitations = context.watch<ReceivedInvitationsProvider>().count;

    // Only finished modules have a section here (K25).
    final sections = switch (user.role) {
      UserRole.customer when user.accountType == AccountType.officeOwner => [
        if (permissions.can(Permission.officeCreate)) const FoundOfficeCard(),
      ],
      UserRole.customer => [
        // Invitations need a verified address.
        if (!account.emailVerified) EmailVerificationSection(account: account),
        if (invitations > 0)
          InvitationBand(count: invitations)
        else if (user.accountType == AccountType.agent)
          const WaitingForInvitationCard(),
      ],
      UserRole.propertyOwner => [
        if (invitations > 0) InvitationBand(count: invitations),
      ],
      UserRole.agent => const [OfficeCard()],
      UserRole.officeOwner => const [OfficeCard(), OfficeSummarySection()],
    };

    return SignedInPage(
      title: 'Merhaba, ${user.fullName.split(' ').first}',
      actions: [
        IconButton(
          tooltip: 'Profil',
          onPressed: _openProfile,
          icon: UserAvatar(
            fullName: user.fullName,
            image: user.avatar,
            radius: 16,
          ),
        ),
      ],
      children: [
        for (final section in [
          if (permissions.state case ViewError(:final error))
            ErrorCard(message: error.message, onRetry: permissions.retry),
          ...sections,
        ]) ...[section, const SizedBox(height: AppSpacing.lg)],
        Card(
          child: ListTile(
            leading: UserAvatar(fullName: user.fullName, image: user.avatar),
            title: Text(user.fullName),
            subtitle: Text(user.roleLabel),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openProfile,
          ),
        ),
      ],
    );
  }
}
