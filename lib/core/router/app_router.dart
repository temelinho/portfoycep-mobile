import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/user_role.dart';
import '../../providers/session_provider.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/splash/session_splash_screen.dart';
import '../../widgets/state_view.dart';
import 'app_routes.dart';
import 'session_redirect.dart';

final _everyRole = UserRole.values.toSet();

/// AR-11: The roles of every page that needs a session.
final _allowedRoles = {AppRoutes.home: _everyRole};

GoRouter createRouter(
  SessionProvider session, {
  String initialLocation = AppRoutes.splash,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: session,
    redirect: (context, state) => sessionRedirect(
      session: session.state,
      path: state.fullPath,
      allowedRoles: _allowedRoles,
    ),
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
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => HomeScreen(
          isAccessDenied: state.uri.queryParameters.containsKey(
            AppRoutes.accessDenied,
          ),
        ),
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
