import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../screens/splash/splash_screen.dart';
import '../../widgets/state_view.dart';
import 'app_routes.dart';

/// Session and role redirects (AR-11, AR-12) come with the auth module.
GoRouter createRouter({String initialLocation = AppRoutes.splash}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: MessageView(
        icon: Icons.search_off,
        message: 'Bu sayfa bulunamadı.',
        actionLabel: 'Ana sayfaya dön',
        onAction: () => context.go(AppRoutes.splash),
      ),
    ),
  );
}
