import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/user_role.dart';

import '../../support/app_tester.dart';
import '../../support/session_harness.dart';

/// TS-35: pages and the roles that may open them.
const _pages = {
  AppRoutes.newOffice: {UserRole.customer},
  AppRoutes.office: {UserRole.officeOwner},
  AppRoutes.invitations: {UserRole.officeOwner},
  AppRoutes.myInvitations: {UserRole.customer, UserRole.propertyOwner},
  AppRoutes.agents: {UserRole.officeOwner},
  '/agents/a1': {UserRole.officeOwner},
  '/agents/a1/properties': {UserRole.officeOwner},
  AppRoutes.search: {...UserRole.values},
  AppRoutes.appointments: {...UserRole.values},
  '/appointments/r1': {...UserRole.values},
  '/properties/10000001/appointment': {UserRole.customer},
  AppRoutes.offers: {...UserRole.values},
  '/offers/10000001_u1': {...UserRole.values},
  AppRoutes.notifications: {...UserRole.values},
  AppRoutes.favorites: {UserRole.customer},
  AppRoutes.owners: {UserRole.officeOwner, UserRole.agent},
  AppRoutes.reports: {UserRole.officeOwner, UserRole.agent},
  AppRoutes.customers: {UserRole.officeOwner, UserRole.agent},
  '/customers/c1': {UserRole.officeOwner, UserRole.agent},
  AppRoutes.requests: {UserRole.customer},
  AppRoutes.newRequest: {UserRole.customer},
  '/requests/u1_1/edit': {UserRole.customer},
  '/requests/u1_1/matches': {UserRole.customer},
  '/properties/10000001/requests': {UserRole.agent},
  AppRoutes.portfolio: {
    UserRole.officeOwner,
    UserRole.agent,
    UserRole.propertyOwner,
  },
  AppRoutes.newProperty: {UserRole.agent},
  '/properties/10000001/edit': {UserRole.officeOwner, UserRole.agent},
  '/properties/10000001': {...UserRole.values},
};

void main() {
  for (final MapEntry(key: path, value: roles) in _pages.entries) {
    for (final role in UserRole.values) {
      final opens = roles.contains(role);
      testWidgets(
        'TS-35: $path, ${role.label}: ${opens ? 'açılır' : 'açılmaz'}',
        (tester) async {
          final hasOffice =
              role == UserRole.officeOwner || role == UserRole.agent;
          final router = await pumpSignedIn(
            tester,
            SessionHarness(),
            role: role,
            accountType: path == AppRoutes.newOffice
                ? AccountType.officeOwner
                : null,
            officeId: hasOffice ? 'o1' : null,
          );
          router.go(path);
          await tester.pumpAndSettle();
          expect(router.state.uri.path, opens ? path : AppRoutes.home);
          expect(
            find.text('Bu sayfaya erişiminiz yok.'),
            opens ? findsNothing : findsOneWidget,
          );
        },
      );
    }
  }

  for (final path in [
    AppRoutes.favorites,
    '/properties/10000001/appointment',
    AppRoutes.requests,
    AppRoutes.newRequest,
    '/requests/u1_1/edit',
    '/requests/u1_1/matches',
  ]) {
    testWidgets('TS-92: $path, davet bekleyen emlakçı: açılmaz', (
      tester,
    ) async {
      final router = await pumpSignedIn(
        tester,
        SessionHarness(),
        accountType: AccountType.agent,
      );
      router.go(path);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.home);
      expect(find.text('Bu sayfaya erişiminiz yok.'), findsOneWidget);
    });
  }

  for (final type in [AccountType.agent, AccountType.customer]) {
    testWidgets('K32: ${type.label} hesabı ofis kurma sayfasını açamaz', (
      tester,
    ) async {
      final router = await pumpSignedIn(
        tester,
        SessionHarness(),
        accountType: type,
      );
      router.go(AppRoutes.newOffice);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.home);
      expect(find.text('Bu sayfaya erişiminiz yok.'), findsOneWidget);
    });
  }
}
