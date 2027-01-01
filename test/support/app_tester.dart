import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoycep/app_providers.dart';
import 'package:portfoycep/core/router/app_router.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/theme/app_theme.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/auth_account.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/user_repository.dart';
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
        ChangeNotifierProvider.value(value: harness.themes),
        ...appProviders(harness.dependencies, session: harness.session),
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
  List<String> ownerIds = const [],
}) async {
  final router = await pumpRoutedApp(tester, harness);
  harness.accounts.add(account);
  await tester.pumpAndSettle();
  harness.emit(
    UserFound(
      userOf(
        account,
        role: role,
        accountType: accountType,
        officeId: officeId,
        ownerIds: ownerIds,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
