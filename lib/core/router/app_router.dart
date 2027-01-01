import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/user_role.dart';
import '../../providers/profile_provider.dart';
import '../../providers/agent_detail_provider.dart';
import '../../providers/agents_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/owners_provider.dart';
import '../../providers/sent_invitations_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../../screens/agent/agent_detail_screen.dart';
import '../../screens/agent/team_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/invitation/my_invitations_screen.dart';
import '../../screens/office/office_form_screen.dart';
import '../../screens/owner/owner_list_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/shell/app_shell.dart';
import '../../screens/splash/session_splash_screen.dart';
import '../../widgets/state_view.dart';
import 'app_routes.dart';
import 'session_redirect.dart';

final _everyRole = UserRole.values.toSet();

/// AR-11: The roles of every page that needs a session.
final _allowedRoles = {
  AppRoutes.home: _everyRole,
  AppRoutes.profile: _everyRole,
  AppRoutes.settings: _everyRole,
  AppRoutes.newOffice: {UserRole.customer},
  AppRoutes.office: {UserRole.officeOwner},
  AppRoutes.invitations: {UserRole.officeOwner},
  AppRoutes.myInvitations: {UserRole.customer, UserRole.propertyOwner},
  AppRoutes.agents: {UserRole.officeOwner},
  AppRoutes.agentDetail: {UserRole.officeOwner},
  AppRoutes.owners: {UserRole.officeOwner, UserRole.agent},
};

/// The pages of each tab. Pages opened from them cover the menu.
List<GoRoute> _tabRoutes(AppTab tab) => switch (tab) {
  AppTab.home => [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => HomeScreen(
        isAccessDenied: state.uri.queryParameters.containsKey(
          AppRoutes.accessDenied,
        ),
      ),
    ),
  ],
  AppTab.agents => [
    for (final (path, showsInvitations) in const [
      (AppRoutes.agents, false),
      (AppRoutes.invitations, true),
    ])
      GoRoute(
        path: path,
        pageBuilder: (context, state) => NoTransitionPage(
          // The same page for both tabs, so that their lists stay loaded.
          key: const ValueKey('team'),
          child: MultiProvider(
            providers: [
              ChangeNotifierProvider(
                create: (context) => AgentsProvider(
                  agents: context.read(),
                  officeId:
                      context.read<SessionProvider>().user?.officeId ?? '',
                ),
              ),
              ChangeNotifierProvider(
                create: (context) => SentInvitationsProvider(
                  connectivity: context.read(),
                  invitations: context.read(),
                  mail: context.read(),
                  officeId:
                      context.read<SessionProvider>().user?.officeId ?? '',
                ),
              ),
            ],
            child: TeamScreen(showsInvitations: showsInvitations),
          ),
        ),
      ),
  ],
  AppTab.profile => [
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => ChangeNotifierProvider(
        create: (context) => ProfileProvider(
          connectivity: context.read(),
          images: context.read(),
          users: context.read(),
        ),
        child: const ProfileScreen(),
      ),
    ),
  ],
};

GoRouter createRouter(
  SessionProvider session, {
  String initialLocation = AppRoutes.splash,
}) {
  UserRole? lastRole;

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: session,
    redirect: (context, state) {
      final current = session.state;
      final role = current is SessionSignedIn ? current.user.role : null;
      final hasRoleChanged = lastRole != null && role != lastRole;
      lastRole = role;
      return sessionRedirect(
        session: current,
        path: state.fullPath,
        allowedRoles: _allowedRoles,
        hasRoleChanged: hasRoleChanged,
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SessionSplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(routes: _tabRoutes(tab)),
        ],
      ),
      GoRoute(
        path: AppRoutes.agentDetail,
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) => AgentDetailProvider(
            agents: context.read(),
            invitations: context.read(),
            connectivity: context.read(),
            officeId: context.read<SessionProvider>().user?.officeId ?? '',
            id: state.pathParameters['id']!,
          ),
          child: const AgentDetailScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      for (final (path, isNew) in const [
        (AppRoutes.newOffice, true),
        (AppRoutes.office, false),
      ])
        GoRoute(
          path: path,
          builder: (context, state) => ChangeNotifierProvider(
            create: (context) => LocationProvider(context.read()),
            child: OfficeFormScreen(isNew: isNew),
          ),
        ),
      GoRoute(
        path: AppRoutes.owners,
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) => OwnersProvider(
            owners: context.read(),
            scope: context.read<SessionProvider>().scope,
          ),
          child: const OwnerListScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.myInvitations,
        builder: (context, state) => const MyInvitationsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: MessageView(
        icon: Icons.search_off,
        message: 'Bu sayfa bulunamadı.',
        actionLabel: 'Ana sayfaya dön',
        onAction: () => context.go(AppRoutes.home),
      ),
    ),
  );
}
