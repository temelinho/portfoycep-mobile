import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../models/app_user.dart';
import '../../models/user_role.dart';
import '../../providers/office_summary_provider.dart';
import '../../providers/record_changes.dart';
import '../../providers/session_provider.dart';

/// Every tab of the app. The order is the order of the branches in the
/// router.
enum AppTab {
  home('Ana sayfa', Icons.home_outlined),
  search('Ara', Icons.search),
  favorites('Favoriler', Icons.favorite_border),
  portfolio('Portföy', Icons.home_work_outlined),
  appointments('Randevu', Icons.event_outlined),
  offers('Teklifler', Icons.handshake_outlined),
  agents('Emlakçılar', Icons.people_outline),
  profile('Profil', Icons.person_outline);

  const AppTab(this.label, this.icon);

  final String label;
  final IconData icon;

  /// A property owner has no portfolio but their own properties.
  String labelFor(UserRole? role) =>
      this == portfolio && role == UserRole.propertyOwner ? 'Mülklerim' : label;
}

/// AR-13: The menu of each role. Every module adds its own tabs.
const _tabsOf = {
  UserRole.customer: [
    AppTab.home,
    AppTab.search,
    AppTab.favorites,
    AppTab.appointments,
    AppTab.profile,
  ],
  UserRole.agent: [
    AppTab.home,
    AppTab.portfolio,
    AppTab.appointments,
    AppTab.offers,
    AppTab.profile,
  ],
  UserRole.propertyOwner: [
    AppTab.home,
    AppTab.portfolio,
    AppTab.appointments,
    AppTab.offers,
    AppTab.profile,
  ],
  UserRole.officeOwner: [
    AppTab.home,
    AppTab.portfolio,
    AppTab.agents,
    AppTab.profile,
  ],
};

/// An agent or office owner without an office only looks at listings (BR-20).
const _tabsWithoutOffice = [AppTab.home, AppTab.search, AppTab.profile];

List<AppTab> _tabsFor(AppUser? user) => switch (user) {
  null => const [AppTab.home],
  AppUser(role: UserRole.customer, isCustomer: false) => _tabsWithoutOffice,
  AppUser(:final role) => _tabsOf[role]!,
};

/// Shows the menu of the role below or beside its pages.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _open(BuildContext context, AppTab tab) {
    // The records may have changed on another tab or by others.
    if (tab == AppTab.home) {
      context.read<OfficeSummaryProvider>().reload();
      context.read<RecordChanges>().report(RecordKind.home);
    }
    // Pressing the open tab goes back to its first page.
    shell.goBranch(tab.index, initialLocation: tab.index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionProvider>().user;
    final role = user?.role;
    final tabs = _tabsFor(user);
    final tab = tabs.indexOf(AppTab.values[shell.currentIndex]);
    // Pages without a tab, such as the search of an agent, are opened from the
    // home page (K50).
    final selected = tab < 0 ? 0 : tab;
    // For a moment while the session ends, before the router reacts.
    final hasMenu = role != null;
    final isWide = MediaQuery.sizeOf(context).width >= AppSizes.wideLayout;

    return PopScope(
      // The back key leaves the app only from the home page.
      canPop: shell.currentIndex == AppTab.home.index,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(context, AppTab.home);
      },
      child: Scaffold(
        body: Row(
          children: [
            if (hasMenu && isWide) ...[
              SafeArea(
                right: false,
                child: NavigationRail(
                  labelType: NavigationRailLabelType.all,
                  selectedIndex: selected,
                  onDestinationSelected: (index) => _open(context, tabs[index]),
                  destinations: [
                    for (final tab in tabs)
                      NavigationRailDestination(
                        icon: Icon(tab.icon),
                        label: Text(tab.labelFor(role)),
                      ),
                  ],
                ),
              ),
              const VerticalDivider(width: 1),
            ],
            // Keeps the pages when the menu moves.
            Expanded(key: const ValueKey('page'), child: shell),
          ],
        ),
        bottomNavigationBar: hasMenu && !isWide
            ? DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: selected,
                  onDestinationSelected: (index) => _open(context, tabs[index]),
                  destinations: [
                    for (final tab in tabs)
                      NavigationDestination(
                        icon: Icon(tab.icon),
                        label: tab.labelFor(role),
                      ),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}
