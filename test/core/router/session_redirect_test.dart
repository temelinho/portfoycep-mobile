import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/router/session_redirect.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/providers/session_state.dart';

import '../../support/session_harness.dart';

void main() {
  const publicPaths = [
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.forgotPassword,
  ];

  String? redirect(SessionState session, String? path) => sessionRedirect(
    session: session,
    path: path,
    allowedRoles: const {
      AppRoutes.home: {...UserRole.values},
      '/reports': {UserRole.officeOwner, UserRole.agent},
    },
  );

  test('oturum bilinmiyorken yalnızca açılış ekranı açılır', () {
    for (final state in [
      const SessionUnknown(),
      SessionUnreadable(AppException(AppErrorKind.network)),
    ]) {
      expect(redirect(state, AppRoutes.splash), isNull);
      expect(redirect(state, AppRoutes.home), AppRoutes.splash);
      expect(redirect(state, AppRoutes.login), AppRoutes.splash);
    }
  });

  test('TS-12: oturumsuz kullanıcı korumalı ekranı açamaz', () {
    const state = SessionSignedOut();
    for (final path in publicPaths) {
      expect(redirect(state, path), isNull);
    }
    expect(redirect(state, AppRoutes.home), AppRoutes.login);
    expect(redirect(state, '/reports'), AppRoutes.login);
    expect(redirect(state, AppRoutes.splash), AppRoutes.login);
  });

  test('TS-12: giriş yapan kullanıcı giriş ekranlarına dönemez', () {
    final state = SessionSignedIn(ayse, userOf(ayse));
    for (final path in [...publicPaths, AppRoutes.splash]) {
      expect(redirect(state, path), AppRoutes.home);
    }
    expect(redirect(state, AppRoutes.home), isNull);
  });

  test('kaydı eksik kullanıcı yalnızca kaydını tamamlar', () {
    const state = SessionProfileMissing(ayse);
    expect(redirect(state, AppRoutes.register), isNull);
    expect(redirect(state, AppRoutes.home), AppRoutes.register);
    expect(redirect(state, AppRoutes.login), AppRoutes.register);
  });

  test('TS-13: rolü uygun olmayan ekran yerine ana sayfa açılır', () {
    SessionState signedIn(UserRole role) =>
        SessionSignedIn(ayse, userOf(ayse, role: role));

    expect(
      redirect(signedIn(UserRole.customer), '/reports'),
      '/home?erisim-yok',
    );
    expect(redirect(signedIn(UserRole.agent), '/reports'), isNull);
  });

  test('rol değişince kapanan sayfadan uyarısız dönülür', () {
    expect(
      sessionRedirect(
        session: SessionSignedIn(ayse, userOf(ayse)),
        path: '/reports',
        allowedRoles: const {
          '/reports': {UserRole.agent},
        },
        hasRoleChanged: true,
      ),
      AppRoutes.home,
    );
  });
}
