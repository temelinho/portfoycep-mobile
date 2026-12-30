import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/state/view_state.dart';
import '../../models/app_user.dart';
import '../../models/permission.dart';
import '../../models/user_role.dart';
import '../../providers/permission_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../../widgets/error_card.dart';
import '../../widgets/user_avatar.dart';
import '../shared/email_verification_section.dart';
import '../shared/signed_in_page.dart';
import 'office_card.dart';
import 'office_summary_section.dart';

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
    const gap = SizedBox(height: AppSpacing.lg);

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
        if (permissions.state case ViewError(:final error)) ...[
          ErrorCard(message: error.message, onRetry: permissions.retry),
          gap,
        ],
        // Only customers can accept invitations, which need a verified address.
        if (user.role == UserRole.customer && !account.emailVerified) ...[
          EmailVerificationSection(account: account),
          gap,
        ],
        if (user.officeId != null) ...[const OfficeCard(), gap],
        if (user case AppUser(
          role: UserRole.officeOwner,
          :final officeId?,
        )) ...[
          OfficeSummarySection(key: ValueKey(officeId), officeId: officeId),
          gap,
        ],
        if (permissions.can(Permission.officeCreate)) ...[
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_business_outlined),
              title: const Text('Ofis kur'),
              subtitle: const Text(
                'Emlak ofisiniz varsa danışmanlarınızla birlikte yönetin.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.newOffice),
            ),
          ),
          gap,
        ],
        Card(
          child: ListTile(
            leading: UserAvatar(fullName: user.fullName, image: user.avatar),
            title: Text(user.fullName),
            subtitle: Text(user.role.label),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openProfile,
          ),
        ),
      ],
    );
  }
}
