import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/connectivity_provider.dart';
import 'providers/email_verification_provider.dart';
import 'providers/office_provider.dart';
import 'providers/office_summary_provider.dart';
import 'providers/open_deals_checker.dart';
import 'providers/permission_provider.dart';
import 'providers/received_invitations_provider.dart';
import 'providers/session_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/agent_repository.dart';
import 'repositories/invitation_repository.dart';
import 'repositories/local_cache_repository.dart';
import 'repositories/location_repository.dart';
import 'repositories/office_repository.dart';
import 'repositories/role_repository.dart';
import 'repositories/user_repository.dart';
import 'screens/splash/startup_gate.dart';
import 'services/auth_service.dart';
import 'services/connectivity_service.dart';
import 'services/image_service.dart';
import 'services/mail_service.dart';

/// Services and repositories that need a started Firebase (AR-02, AR-05).
class AppDependencies {
  const AppDependencies({
    required this.auth,
    required this.connectivity,
    required this.images,
    required this.mail,
    required this.users,
    required this.roles,
    required this.locations,
    required this.offices,
    required this.invitations,
    required this.agents,
    required this.cache,
  });

  final AuthService auth;
  final ConnectivityService connectivity;
  final ImageService images;
  final MailService mail;
  final UserRepository users;
  final RoleRepository roles;
  final LocationRepository locations;
  final OfficeRepository offices;
  final InvitationRepository invitations;
  final AgentRepository agents;
  final LocalCacheRepository cache;
}

class PortfoyCepApp extends StatelessWidget {
  const PortfoyCepApp({
    super.key,
    required this.themes,
    required this.initialize,
  });

  final ThemeProvider themes;

  /// Prepares the backend before the first screen opens.
  final Future<AppDependencies> Function() initialize;

  static const _title = 'PortföyCep';
  static const _locale = Locale('tr', 'TR');

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: themes,
      child: StartupGate(
        initialize: initialize,
        // Without a navigator, so that the address in the browser stays as is.
        frame: (screen) => MaterialApp(
          title: _title,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themes.mode,
          locale: _locale,
          supportedLocales: const [_locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => screen,
        ),
        builder: (dependencies) => MultiProvider(
          providers: [
            Provider.value(value: dependencies.connectivity),
            Provider.value(value: dependencies.images),
            Provider.value(value: dependencies.mail),
            Provider.value(value: dependencies.users),
            Provider.value(value: dependencies.locations),
            Provider.value(value: dependencies.invitations),
            Provider.value(value: dependencies.agents),
            ChangeNotifierProvider(
              create: (_) => ConnectivityProvider(dependencies.connectivity),
            ),
            ChangeNotifierProvider(
              create: (_) => SessionProvider(
                auth: dependencies.auth,
                connectivity: dependencies.connectivity,
                users: dependencies.users,
                cache: dependencies.cache,
              ),
            ),
            ChangeNotifierProxyProvider<SessionProvider, PermissionProvider>(
              create: (_) => PermissionProvider(dependencies.roles),
              // The home page shows the error when they cannot be read.
              lazy: false,
              update: (_, session, permissions) =>
                  permissions!..follow(session.state),
            ),
            ChangeNotifierProxyProvider<SessionProvider, OfficeProvider>(
              create: (_) => OfficeProvider(
                connectivity: dependencies.connectivity,
                locations: dependencies.locations,
                offices: dependencies.offices,
                openDeals: const OpenDealsChecker(),
              ),
              update: (_, session, office) => office!..follow(session.state),
            ),
            ChangeNotifierProxyProvider<
              SessionProvider,
              ReceivedInvitationsProvider
            >(
              create: (_) => ReceivedInvitationsProvider(
                connectivity: dependencies.connectivity,
                invitations: dependencies.invitations,
                openDeals: const OpenDealsChecker(),
              ),
              update: (_, session, received) =>
                  received!..follow(session.state),
            ),
            ChangeNotifierProxyProvider<SessionProvider, OfficeSummaryProvider>(
              create: (_) => OfficeSummaryProvider(
                agents: dependencies.agents,
                invitations: dependencies.invitations,
              ),
              update: (_, session, summary) => summary!..follow(session.state),
            ),
            ChangeNotifierProxyProvider<
              SessionProvider,
              EmailVerificationProvider
            >(
              create: (_) => EmailVerificationProvider(
                auth: dependencies.auth,
                connectivity: dependencies.connectivity,
              ),
              // Registration and sign-out change the waiting time.
              update: (_, _, verification) => verification!..syncWait(),
            ),
          ],
          child: const _RoutedApp(),
        ),
      ),
    );
  }
}

class _RoutedApp extends StatefulWidget {
  const _RoutedApp();

  @override
  State<_RoutedApp> createState() => _RoutedAppState();
}

class _RoutedAppState extends State<_RoutedApp> {
  late final GoRouter _router = createRouter(context.read<SessionProvider>());

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: PortfoyCepApp._title,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeProvider>().mode,
      locale: PortfoyCepApp._locale,
      supportedLocales: const [PortfoyCepApp._locale],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
    );
  }
}
