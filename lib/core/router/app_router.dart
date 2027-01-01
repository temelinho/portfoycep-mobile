import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/app_notification.dart';
import '../../models/app_user.dart';
import '../../models/portfolio_scope.dart';
import '../../models/record_scope.dart';
import '../../models/user_role.dart';
import '../../providers/customer_detail_provider.dart';
import '../../providers/customers_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/request_form_provider.dart';
import '../../providers/requests_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/agent_detail_provider.dart';
import '../../providers/agents_provider.dart';
import '../../providers/appointment_detail_provider.dart';
import '../../providers/appointment_form_provider.dart';
import '../../providers/appointments_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/offer_detail_provider.dart';
import '../../providers/offers_provider.dart';
import '../../providers/owners_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/property_detail_provider.dart';
import '../../providers/property_form_provider.dart';
import '../../providers/search_provider.dart';
import '../../providers/sent_invitations_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../../screens/agent/agent_detail_screen.dart';
import '../../screens/agent/team_screen.dart';
import '../../screens/appointment/appointment_detail_screen.dart';
import '../../screens/appointment/appointment_form_screen.dart';
import '../../screens/appointment/appointments_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/customer/customer_detail_screen.dart';
import '../../screens/customer/customers_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/invitation/my_invitations_screen.dart';
import '../../screens/notification/notifications_screen.dart';
import '../../screens/offer/offer_detail_screen.dart';
import '../../screens/offer/offers_screen.dart';
import '../../screens/office/office_form_screen.dart';
import '../../screens/owner/owner_list_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/property/portfolio_screen.dart';
import '../../screens/property/property_detail_screen.dart';
import '../../screens/property/property_form_screen.dart';
import '../../screens/report/reports_screen.dart';
import '../../screens/request/request_form_screen.dart';
import '../../screens/request/request_matches_screen.dart';
import '../../screens/request/requests_screen.dart';
import '../../screens/search/favorites_screen.dart';
import '../../screens/search/search_screen.dart';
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
  AppRoutes.agentProperties: {UserRole.officeOwner},
  AppRoutes.search: _everyRole,
  AppRoutes.appointments: _everyRole,
  AppRoutes.appointment: _everyRole,
  AppRoutes.newAppointment: {UserRole.customer},
  AppRoutes.offers: _everyRole,
  AppRoutes.offer: _everyRole,
  AppRoutes.notifications: _everyRole,
  AppRoutes.favorites: {UserRole.customer},
  AppRoutes.owners: {UserRole.officeOwner, UserRole.agent},
  AppRoutes.reports: {UserRole.officeOwner, UserRole.agent},
  AppRoutes.customers: {UserRole.officeOwner, UserRole.agent},
  AppRoutes.customer: {UserRole.officeOwner, UserRole.agent},
  AppRoutes.requests: {UserRole.customer},
  AppRoutes.newRequest: {UserRole.customer},
  AppRoutes.editRequest: {UserRole.customer},
  AppRoutes.requestMatches: {UserRole.customer},
  AppRoutes.propertyRequests: {UserRole.agent},
  AppRoutes.portfolio: {
    UserRole.officeOwner,
    UserRole.agent,
    UserRole.propertyOwner,
  },
  AppRoutes.newProperty: {UserRole.agent},
  AppRoutes.editProperty: {UserRole.officeOwner, UserRole.agent},
  AppRoutes.property: _everyRole,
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
  AppTab.search => [
    GoRoute(
      path: AppRoutes.search,
      builder: (context, state) => ChangeNotifierProvider(
        create: (context) =>
            SearchProvider(properties: context.read(), changes: context.read()),
        child: const SearchScreen(),
      ),
    ),
  ],
  AppTab.favorites => [
    GoRoute(
      path: AppRoutes.favorites,
      builder: (context, state) => _withUser(
        context,
        (user) => ChangeNotifierProvider(
          create: (context) => FavoritesProvider(
            favorites: context.read(),
            connectivity: context.read(),
            changes: context.read(),
            userId: user.id,
          ),
          child: const FavoritesScreen(),
        ),
      ),
    ),
  ],
  AppTab.portfolio => [
    GoRoute(
      path: AppRoutes.portfolio,
      builder: (context, state) {
        final user = context.read<SessionProvider>().user;
        if (user?.role == UserRole.propertyOwner) {
          return ChangeNotifierProvider(
            create: (context) => OwnedPropertiesProvider(
              properties: context.read(),
              ownerIds: user!.ownerIds,
            ),
            child: const OwnedPropertiesScreen(),
          );
        }
        final group = PortfolioGroup.parse(state.uri.queryParameters['durum']);
        return ChangeNotifierProvider(
          create: (context) => PortfolioProvider(
            properties: context.read(),
            changes: context.read(),
            scope: context.read<SessionProvider>().scope,
            group: group,
          ),
          child: PortfolioScreen(group: group),
        );
      },
    ),
  ],
  AppTab.appointments => [
    GoRoute(
      path: AppRoutes.appointments,
      builder: (context, state) => _withUser(
        context,
        (user) => ChangeNotifierProvider(
          create: (context) => AppointmentsProvider(
            appointments: context.read(),
            changes: context.read(),
            scope: RecordScope.of(user),
          ),
          child: const AppointmentsScreen(),
        ),
      ),
    ),
  ],
  AppTab.offers => [
    GoRoute(
      path: AppRoutes.offers,
      builder: (context, state) => _withUser(
        context,
        (user) => ChangeNotifierProvider(
          create: (context) => OffersProvider(
            offers: context.read(),
            changes: context.read(),
            scope: RecordScope.of(user),
          ),
          child: OffersScreen(viewer: user.role),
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

/// For a moment while the session ends, before the router reacts, there is no
/// user.
Widget _withUser(BuildContext context, Widget Function(AppUser user) build) {
  final user = context.read<SessionProvider>().user;
  return user == null ? const Scaffold() : build(user);
}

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
            changes: context.read(),
            officeId: context.read<SessionProvider>().user?.officeId ?? '',
            id: state.pathParameters['id']!,
          ),
          child: const AgentDetailScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.agentProperties,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ChangeNotifierProvider(
            create: (context) => PortfolioProvider(
              properties: context.read(),
              changes: context.read(),
              scope: PortfolioScope(
                officeId: context.read<SessionProvider>().scope.officeId,
                agentId: id,
              ),
            ),
            child: const PortfolioScreen(
              group: PortfolioGroup.published,
              isOfAgent: true,
            ),
          );
        },
      ),
      for (final path in const [AppRoutes.newProperty, AppRoutes.editProperty])
        GoRoute(
          path: path,
          builder: (context, state) => _withUser(
            context,
            (user) => ChangeNotifierProvider(
              create: (context) => PropertyFormProvider(
                properties: context.read(),
                features: context.read(),
                locations: context.read(),
                matches: context.read(),
                connectivity: context.read(),
                changes: context.read(),
                user: user,
                savedId: state.pathParameters['id'],
              ),
              child: const PropertyFormScreen(),
            ),
          ),
        ),
      GoRoute(
        path: AppRoutes.property,
        builder: (context, state) => _withUser(
          context,
          (user) => ChangeNotifierProvider(
            key: ValueKey(state.pathParameters['id']),
            create: (context) => PropertyDetailProvider(
              properties: context.read(),
              photos: context.read(),
              features: context.read(),
              agents: context.read(),
              offers: context.read(),
              deals: context.read(),
              notifications: context.read(),
              matches: context.read(),
              connectivity: context.read(),
              changes: context.read(),
              user: user,
              id: state.pathParameters['id']!,
            ),
            child: const PropertyDetailScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.appointment,
        builder: (context, state) => _withUser(
          context,
          (user) => ChangeNotifierProvider(
            key: ValueKey(state.pathParameters['id']),
            create: (context) => AppointmentDetailProvider(
              appointments: context.read(),
              properties: context.read(),
              agents: context.read(),
              notifications: context.read(),
              connectivity: context.read(),
              changes: context.read(),
              user: user,
              id: state.pathParameters['id']!,
            ),
            child: const AppointmentDetailScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.newAppointment,
        builder: (context, state) => _withUser(
          context,
          (user) => ChangeNotifierProvider(
            create: (context) => AppointmentFormProvider(
              appointments: context.read(),
              properties: context.read(),
              notifications: context.read(),
              connectivity: context.read(),
              changes: context.read(),
              customer: user,
              propertyId: state.pathParameters['id']!,
            ),
            child: const AppointmentFormScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.offer,
        builder: (context, state) => _withUser(
          context,
          (user) => ChangeNotifierProvider(
            key: ValueKey(state.pathParameters['id']),
            create: (context) => OfferDetailProvider(
              offers: context.read(),
              properties: context.read(),
              agents: context.read(),
              notifications: context.read(),
              deals: context.read(),
              connectivity: context.read(),
              changes: context.read(),
              user: user,
              id: state.pathParameters['id']!,
            ),
            child: const OfferDetailScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.reports,
        builder: (context, state) => _withUser(
          context,
          (user) => ChangeNotifierProvider(
            create: (context) => ReportProvider(
              reports: context.read(),
              properties: context.read(),
              agents: context.read(),
              user: user,
            ),
            child: const ReportsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.customers,
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) => CustomersProvider(
            customers: context.read(),
            changes: context.read(),
            scope: context.read<SessionProvider>().scope,
          ),
          child: const CustomersScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.customer,
        builder: (context, state) => _withUser(
          context,
          (user) => ChangeNotifierProvider(
            key: ValueKey(state.pathParameters['id']),
            create: (context) => CustomerDetailProvider(
              customers: context.read(),
              appointments: context.read(),
              offers: context.read(),
              connectivity: context.read(),
              changes: context.read(),
              user: user,
              id: state.pathParameters['id']!,
            ),
            child: const CustomerDetailScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.requests,
        builder: (context, state) => _withUser(
          context,
          (user) => ChangeNotifierProvider(
            create: (context) => RequestsProvider(
              requests: context.read(),
              connectivity: context.read(),
              changes: context.read(),
              customerId: user.id,
            ),
            child: const RequestsScreen(),
          ),
        ),
      ),
      for (final path in [AppRoutes.newRequest, AppRoutes.editRequest])
        GoRoute(
          path: path,
          builder: (context, state) => _withUser(
            context,
            (user) => ChangeNotifierProvider(
              key: ValueKey(state.pathParameters['id']),
              create: (context) => RequestFormProvider(
                requests: context.read(),
                locations: context.read(),
                connectivity: context.read(),
                changes: context.read(),
                customerId: user.id,
                requestId: state.pathParameters['id'],
              ),
              child: const RequestFormScreen(),
            ),
          ),
        ),
      GoRoute(
        path: AppRoutes.requestMatches,
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey(state.pathParameters['id']),
          create: (context) => RequestMatchesProvider(
            requests: context.read(),
            properties: context.read(),
            requestId: state.pathParameters['id']!,
          ),
          child: const RequestMatchesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.propertyRequests,
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey(state.pathParameters['id']),
          create: (context) => PropertyRequestsProvider(
            requests: context.read(),
            properties: context.read(),
            propertyId: state.pathParameters['id']!,
          ),
          child: const PropertyRequestsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => _withUser(
          context,
          (user) => ChangeNotifierProvider(
            create: (context) => NotificationsProvider(
              notifications: context.read(),
              connectivity: context.read(),
              recipientIds: recipientIdsOf(user),
            ),
            child: const NotificationsScreen(),
          ),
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
