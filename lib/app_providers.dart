import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'providers/connectivity_provider.dart';
import 'providers/email_verification_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/match_notifier.dart';
import 'providers/office_provider.dart';
import 'providers/office_summary_provider.dart';
import 'providers/open_deals_checker.dart';
import 'providers/permission_provider.dart';
import 'providers/property_deals.dart';
import 'providers/received_invitations_provider.dart';
import 'providers/record_changes.dart';
import 'providers/session_provider.dart';
import 'repositories/agent_repository.dart';
import 'repositories/appointment_repository.dart';
import 'repositories/customer_repository.dart';
import 'repositories/favorite_repository.dart';
import 'repositories/feature_repository.dart';
import 'repositories/invitation_repository.dart';
import 'repositories/local_cache_repository.dart';
import 'repositories/location_repository.dart';
import 'repositories/notification_repository.dart';
import 'repositories/offer_repository.dart';
import 'repositories/office_repository.dart';
import 'repositories/owner_repository.dart';
import 'repositories/photo_repository.dart';
import 'repositories/property_repository.dart';
import 'repositories/report_repository.dart';
import 'repositories/request_repository.dart';
import 'repositories/role_repository.dart';
import 'repositories/user_repository.dart';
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
    required this.owners,
    required this.properties,
    required this.photos,
    required this.features,
    required this.favorites,
    required this.appointments,
    required this.offers,
    required this.customers,
    required this.requests,
    required this.reports,
    required this.notifications,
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
  final OwnerRepository owners;
  final PropertyRepository properties;
  final PhotoRepository photos;
  final FeatureRepository features;
  final FavoriteRepository favorites;
  final AppointmentRepository appointments;
  final OfferRepository offers;
  final CustomerRepository customers;
  final RequestRepository requests;
  final ReportRepository reports;
  final NotificationRepository notifications;
  final LocalCacheRepository cache;
}

/// Everything that the screens read. Tests pass their own [session].
List<SingleChildWidget> appProviders(
  AppDependencies dependencies, {
  SessionProvider? session,
}) => [
  Provider(
    create: (_) => RecordChanges(),
    dispose: (_, changes) => changes.dispose(),
  ),
  Provider.value(value: dependencies.connectivity),
  Provider.value(value: dependencies.images),
  Provider.value(value: dependencies.mail),
  Provider.value(value: dependencies.users),
  Provider.value(value: dependencies.locations),
  Provider.value(value: dependencies.invitations),
  Provider.value(value: dependencies.agents),
  Provider.value(value: dependencies.owners),
  Provider.value(value: dependencies.properties),
  Provider.value(value: dependencies.photos),
  Provider.value(value: dependencies.features),
  Provider.value(value: dependencies.favorites),
  Provider.value(value: dependencies.appointments),
  Provider.value(value: dependencies.offers),
  Provider.value(value: dependencies.customers),
  Provider.value(value: dependencies.requests),
  Provider.value(value: dependencies.reports),
  Provider.value(value: dependencies.notifications),
  Provider.value(
    value: MatchNotifier(
      requests: dependencies.requests,
      notifications: dependencies.notifications,
    ),
  ),
  Provider.value(
    value: PropertyDeals(
      appointments: dependencies.appointments,
      offers: dependencies.offers,
      notifications: dependencies.notifications,
    ),
  ),
  ChangeNotifierProvider(
    create: (_) => ConnectivityProvider(dependencies.connectivity),
  ),
  if (session != null)
    ChangeNotifierProvider.value(value: session)
  else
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
    update: (_, session, permissions) => permissions!..follow(session.state),
  ),
  ChangeNotifierProxyProvider<SessionProvider, OfficeProvider>(
    create: (_) => OfficeProvider(
      connectivity: dependencies.connectivity,
      locations: dependencies.locations,
      offices: dependencies.offices,
      openDeals: OpenDealsChecker(
        appointments: dependencies.appointments,
        offers: dependencies.offers,
        requests: dependencies.requests,
      ),
    ),
    update: (_, session, office) => office!..follow(session.state),
  ),
  ChangeNotifierProxyProvider<SessionProvider, ReceivedInvitationsProvider>(
    create: (_) => ReceivedInvitationsProvider(
      connectivity: dependencies.connectivity,
      invitations: dependencies.invitations,
      openDeals: OpenDealsChecker(
        appointments: dependencies.appointments,
        offers: dependencies.offers,
        requests: dependencies.requests,
      ),
      notifications: dependencies.notifications,
    ),
    update: (_, session, received) => received!..follow(session.state),
  ),
  ChangeNotifierProxyProvider<SessionProvider, UnreadCountProvider>(
    create: (_) => UnreadCountProvider(dependencies.notifications),
    update: (_, session, unread) => unread!..follow(session.state),
  ),
  ChangeNotifierProxyProvider<SessionProvider, OfficeSummaryProvider>(
    create: (_) => OfficeSummaryProvider(
      agents: dependencies.agents,
      invitations: dependencies.invitations,
    ),
    update: (_, session, summary) => summary!..follow(session.state),
  ),
  ChangeNotifierProxyProvider<SessionProvider, EmailVerificationProvider>(
    create: (_) => EmailVerificationProvider(
      auth: dependencies.auth,
      connectivity: dependencies.connectivity,
    ),
    // Registration and sign-out change the waiting time.
    update: (_, _, verification) => verification!..syncWait(),
  ),
];
