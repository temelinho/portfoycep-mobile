import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:portfoycep/core/router/app_router.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/theme/app_theme.dart';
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
}) async {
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
    ChangeNotifierProvider.value(
      value: harness.session,
      child: MaterialApp.router(
        theme: theme ?? AppTheme.light,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pump();
  return router;
}
