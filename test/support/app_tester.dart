import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoycep/core/router/app_router.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/theme/app_theme.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/auth_account.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/providers/connectivity_provider.dart';
import 'package:portfoycep/providers/email_verification_provider.dart';
import 'package:portfoycep/providers/office_provider.dart';
import 'package:portfoycep/providers/office_summary_provider.dart';
import 'package:portfoycep/providers/open_deals_checker.dart';
import 'package:portfoycep/providers/permission_provider.dart';
import 'package:portfoycep/providers/received_invitations_provider.dart';
import 'package:portfoycep/providers/session_provider.dart';
import 'package:portfoycep/repositories/agent_repository.dart';
import 'package:portfoycep/repositories/invitation_repository.dart';
import 'package:portfoycep/repositories/location_repository.dart';
import 'package:portfoycep/repositories/user_repository.dart';
import 'package:portfoycep/services/connectivity_service.dart';
import 'package:portfoycep/services/image_service.dart';
import 'package:portfoycep/services/mail_service.dart';
import 'package:provider/provider.dart';

import 'session_harness.dart';

/// Opens the routed app on the smallest supported screen with enlarged text
/// (NFR-06, TS-17). An overflow fails the test.
Future<GoRouter> pumpRoutedApp(
  WidgetTester tester,
  SessionHarness harness, {
  String initialLocation = AppRoutes.splash,
  Size size = const Size(360, 640),
  ThemeData? theme,
  double textScale = 1.3,
}) async {
  await initializeDateFormatting('tr_TR');
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = createRouter(
    harness.session,
    initialLocation: initialLocation,
  );
  addTearDown(router.dispose);
  addTearDown(harness.session.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<UserRepository>.value(value: harness.users),
        Provider<ConnectivityService>.value(value: harness.connectivity),
        Provider<ImageService>.value(value: harness.images),
        Provider<MailService>.value(value: harness.mail),
        Provider<LocationRepository>.value(value: harness.locations),
        Provider<InvitationRepository>.value(value: harness.invitations),
        Provider<AgentRepository>.value(value: harness.agents),
        ChangeNotifierProvider.value(value: harness.session),
        ChangeNotifierProxyProvider<SessionProvider, PermissionProvider>(
          create: (_) => PermissionProvider(harness.roles),
          update: (_, session, permissions) =>
              permissions!..follow(session.state),
        ),
        ChangeNotifierProxyProvider<SessionProvider, OfficeProvider>(
          create: (_) => OfficeProvider(
            connectivity: harness.connectivity,
            locations: harness.locations,
            offices: harness.offices,
            openDeals: const OpenDealsChecker(),
          ),
          update: (_, session, office) => office!..follow(session.state),
        ),
        ChangeNotifierProxyProvider<
          SessionProvider,
          ReceivedInvitationsProvider
        >(
          create: (_) => ReceivedInvitationsProvider(
            connectivity: harness.connectivity,
            invitations: harness.invitations,
            openDeals: const OpenDealsChecker(),
          ),
          update: (_, session, received) => received!..follow(session.state),
        ),
        ChangeNotifierProxyProvider<SessionProvider, OfficeSummaryProvider>(
          create: (_) => OfficeSummaryProvider(
            agents: harness.agents,
            invitations: harness.invitations,
          ),
          update: (_, session, summary) => summary!..follow(session.state),
        ),
        ChangeNotifierProvider.value(value: harness.themes),
        ChangeNotifierProvider(
          create: (_) => ConnectivityProvider(harness.connectivity),
        ),
        ChangeNotifierProvider(
          create: (_) => EmailVerificationProvider(
            auth: harness.auth,
            connectivity: harness.connectivity,
          )..syncWait(),
        ),
      ],
      child: MaterialApp.router(
        theme: theme ?? AppTheme.light,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pump();
  return router;
}

/// Opens the home page of a signed-in user.
Future<GoRouter> pumpSignedIn(
  WidgetTester tester,
  SessionHarness harness, {
  AuthAccount account = ayse,
  UserRole role = UserRole.customer,
  AccountType? accountType,
  String? officeId,
}) async {
  final router = await pumpRoutedApp(tester, harness);
  harness.accounts.add(account);
  await tester.pumpAndSettle();
  harness.emit(
    UserFound(
      userOf(account, role: role, accountType: accountType, officeId: officeId),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
