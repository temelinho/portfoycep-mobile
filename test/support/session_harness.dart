import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/app_providers.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/app_user.dart';
import 'package:portfoycep/models/auth_account.dart';
import 'package:portfoycep/models/mail_result.dart';
import 'package:portfoycep/models/permission.dart';
import 'package:portfoycep/models/portfolio_scope.dart';
import 'package:portfoycep/models/app_notification.dart';
import 'package:portfoycep/models/appointment.dart';
import 'package:portfoycep/models/offer.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/property_filter.dart';
import 'package:portfoycep/models/property_photo.dart';
import 'package:portfoycep/models/record_scope.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/providers/session_provider.dart';
import 'package:portfoycep/providers/theme_provider.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/repositories/agent_repository.dart';
import 'package:portfoycep/repositories/appointment_repository.dart';
import 'package:portfoycep/models/customer_request.dart';
import 'package:portfoycep/repositories/customer_repository.dart';
import 'package:portfoycep/repositories/invitation_repository.dart';
import 'package:portfoycep/models/report.dart';
import 'package:portfoycep/repositories/report_repository.dart';
import 'package:portfoycep/repositories/request_repository.dart';
import 'package:portfoycep/repositories/local_cache_repository.dart';
import 'package:portfoycep/repositories/location_repository.dart';
import 'package:portfoycep/repositories/notification_repository.dart';
import 'package:portfoycep/repositories/offer_repository.dart';
import 'package:portfoycep/repositories/office_repository.dart';
import 'package:portfoycep/repositories/owner_repository.dart';
import 'package:portfoycep/repositories/property_repository.dart';
import 'package:portfoycep/repositories/photo_repository.dart';
import 'package:portfoycep/repositories/favorite_repository.dart';
import 'package:portfoycep/repositories/feature_repository.dart';
import 'package:portfoycep/repositories/role_repository.dart';
import 'package:portfoycep/repositories/user_repository.dart';
import 'package:portfoycep/services/auth_service.dart';
import 'package:portfoycep/services/connectivity_service.dart';
import 'package:portfoycep/services/image_service.dart';
import 'package:portfoycep/services/mail_service.dart';
import 'package:portfoycep/services/settings_service.dart';

import 'sample_data.dart';
import 'sample_data.dart' as sample show features;

class MockAuthService extends Mock implements AuthService {}

class MockConnectivityService extends Mock implements ConnectivityService {}

class MockUserRepository extends Mock implements UserRepository {}

class MockRoleRepository extends Mock implements RoleRepository {}

class MockLocationRepository extends Mock implements LocationRepository {}

class MockOfficeRepository extends Mock implements OfficeRepository {}

class MockInvitationRepository extends Mock implements InvitationRepository {}

class MockAgentRepository extends Mock implements AgentRepository {}

class MockOwnerRepository extends Mock implements OwnerRepository {}

class MockPropertyRepository extends Mock implements PropertyRepository {}

class MockPhotoRepository extends Mock implements PhotoRepository {}

class MockFeatureRepository extends Mock implements FeatureRepository {}

class MockFavoriteRepository extends Mock implements FavoriteRepository {}

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

class MockOfferRepository extends Mock implements OfferRepository {}

class MockCustomerRepository extends Mock implements CustomerRepository {}

class MockRequestRepository extends Mock implements RequestRepository {}

class MockReportRepository extends Mock implements ReportRepository {}

class MockNotificationRepository extends Mock
    implements NotificationRepository {}

class MockImageService extends Mock implements ImageService {}

class MockMailService extends Mock implements MailService {}

class MockSettingsService extends Mock implements SettingsService {}

class MockLocalCacheRepository extends Mock implements LocalCacheRepository {}

const ayse = AuthAccount(
  uid: 'u1',
  email: 'ayse@example.com',
  emailVerified: false,
);

const verifiedAyse = AuthAccount(
  uid: 'u1',
  email: 'ayse@example.com',
  emailVerified: true,
);

AppUser userOf(
  AuthAccount account, {
  UserRole role = UserRole.customer,
  AccountType? accountType,
  String? officeId,
  List<String> ownerIds = const [],
}) => AppUser(
  id: account.uid,
  fullName: 'Ayşe Yılmaz',
  email: account.email,
  phone: '05321234567',
  role: role,
  accountType: accountType ?? AccountType.ofRole(role),
  officeId: officeId,
  ownerIds: ownerIds,
);

/// The permissions that are written to the real project.
Set<Permission> permissionsOf(UserRole role) {
  final roles =
      jsonDecode(File('tool/seed/roles.json').readAsStringSync()) as Map;
  final ids = (roles[role.id] as Map)['permissions'] as List;
  return ids.map(Permission.tryParse).nonNulls.toSet();
}

/// A [SessionProvider] whose backend is played by the test.
class SessionHarness {
  SessionHarness() {
    registerFallbackValue(ayse);
    registerFallbackValue(userOf(ayse));
    registerFallbackValue(ThemeMode.system);
    registerFallbackValue(UserRole.customer);
    registerFallbackValue(AccountType.customer);
    registerFallbackValue(yilmazEmlak);
    when(() => roles.permissionsOf(any())).thenAnswer(
      (call) async =>
          permissionsOf(call.positionalArguments.single as UserRole),
    );
    when(locations.cities).thenAnswer((_) async => cities);
    when(() => locations.city(any())).thenAnswer(
      (call) async => cities.firstWhere(
        (city) => city.id == call.positionalArguments.single,
      ),
    );
    when(offices.newId).thenReturn(yilmazEmlak.id);
    when(() => offices.read(any())).thenAnswer((_) async => yilmazEmlak);
    when(() => offices.found(any())).thenAnswer((_) async {});
    when(() => offices.update(any())).thenAnswer((_) async {});
    when(
      () => invitations.agentEmail(
        officeId: any(named: 'officeId'),
        agentId: any(named: 'agentId'),
      ),
    ).thenAnswer((_) async => null);
    when(() => agents.countActive(any())).thenAnswer((_) async => 0);
    when(() => agents.active(any(), after: any(named: 'after')))
        .thenAnswer((_) async => const ResultPage([]));
    when(
      () => agents.read(any()),
    ).thenAnswer((call) async => agentOf('${call.positionalArguments.single}'));
    registerFallbackValue(invitationOf('i1'));
    when(() => invitations.received(any())).thenAnswer((_) async => []);
    when(invitations.newId).thenReturn('yeni');
    when(invitations.newOwnerId).thenReturn('w1');
    when(() => invitations.countPending(any())).thenAnswer((_) async => 0);
    when(
      () => invitations.sent(
        any(),
        isPending: any(named: 'isPending'),
        after: any(named: 'after'),
      ),
    ).thenAnswer((_) async => const ResultPage([]));
    whenMailed(MailResult.disabled);
    when(() => images.hasCamera).thenReturn(true);
    when(
      () => images.recoverLost(
        maxBytes: any(named: 'maxBytes'),
        size: any(named: 'size'),
      ),
    ).thenAnswer((_) async => null);
    when(settings.readThemeMode).thenAnswer((_) async => null);
    when(() => settings.saveThemeMode(any())).thenAnswer((_) async {});
    when(() => users.updateProfile(any())).thenAnswer(
      (call) async =>
          emit(UserFound(call.positionalArguments.single as AppUser)),
    );
    when(() => auth.accountChanges).thenAnswer((_) => accounts.stream);
    when(
      () => auth.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => accounts.add(ayse));
    when(
      () => auth.register(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {
      accounts.add(ayse);
      return ayse;
    });
    when(() => auth.sendPasswordReset(any())).thenAnswer((_) async {});
    when(auth.sendVerificationEmail).thenAnswer((_) async {});
    when(auth.signOut).thenAnswer((_) async => accounts.add(null));
    registerFallbackValue(const PortfolioScope(officeId: 'o1'));
    registerFallbackValue(ownerOf('w1'));
    when(owners.newId).thenReturn('w9');
    when(() => owners.add(any())).thenAnswer((_) async {});
    when(() => owners.update(any(), scope: any(named: 'scope')))
        .thenAnswer((_) async {});
    when(() => owners.list(any(), after: any(named: 'after')))
        .thenAnswer((_) async => const ResultPage([]));
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(<PropertyStatus>{});
    registerFallbackValue(PropertyStatus.draft);
    registerFallbackValue(contentOf());
    registerFallbackValue(detailsOfProperty);
    registerFallbackValue(propertyOf('1'));
    registerFallbackValue(agentOf('a1'));
    registerFallbackValue(PropertyPhoto(id: '0', data: Uint8List(0)));
    when(features.all).thenAnswer((_) async => sample.features);
    registerFallbackValue(const RecordScope([]));
    registerFallbackValue(appointmentOf('r1'));
    registerFallbackValue(userOf(ayse));
    registerFallbackValue(
      const NewNotification(
        type: NotificationType.appointmentRequested,
        sourceId: '',
        recipientId: '',
        actorId: '',
        subject: '',
      ),
    );
    when(() => appointments.upcoming(any(), after: any(named: 'after')))
        .thenAnswer((_) async => const ResultPage([]));
    when(() => appointments.past(any(), after: any(named: 'after')))
        .thenAnswer((_) async => const ResultPage([]));
    when(() => appointments.openOf(any(), any())).thenAnswer((_) async => []);
    when(() => appointments.ensureFree(any(), any())).thenAnswer((_) async {});
    when(() => appointments.read(any())).thenAnswer(
      (call) async => appointmentOf('${call.positionalArguments.single}'),
    );
    when(() => appointments.readContact(any())).thenAnswer(
      (_) async => const CustomerContact(name: 'Can Er', phone: '05351234567'),
    );
    when(() => appointments.readNote(any())).thenAnswer((_) async => null);
    when(() => appointments.takenTimes(any(), any()))
        .thenAnswer((_) async => {});
    registerFallbackValue(offerOf());
    registerFallbackValue(OfferAction.offer);
    when(
      () => offers.list(
        any(),
        isOpen: any(named: 'isOpen'),
        after: any(named: 'after'),
      ),
    ).thenAnswer((_) async => const ResultPage([]));
    when(() => offers.find(any(), any())).thenAnswer((_) async => null);
    when(() => offers.openOf(any(), any())).thenAnswer((_) async => []);
    when(() => offers.read(any())).thenAnswer((_) async => offerOf());
    when(() => offers.history(any())).thenAnswer((_) async => []);
    when(() => offers.readContact(any())).thenAnswer(
      (_) async => const CustomerContact(name: 'Can Er', phone: '05351234567'),
    );
    when(() => properties.readIfVisible(any())).thenAnswer(
      (call) async => propertyOf('${call.positionalArguments.single}'),
    );
    registerFallbackValue(customerOf('c1'));
    registerFallbackValue(requestContentOf());
    registerFallbackValue(RequestStatus.active);
    when(customers.newId).thenReturn('yeni');
    when(() => customers.newNoteId(any())).thenReturn('n9');
    when(() => customers.list(any(), after: any(named: 'after')))
        .thenAnswer((_) async => const ResultPage([]));
    when(() => customers.read(any())).thenAnswer(
      (call) async => customerOf('${call.positionalArguments.single}'),
    );
    when(() => customers.find(any())).thenAnswer((_) async => null);
    when(() => customers.notes(any())).thenAnswer((_) async => []);
    when(() => customers.add(any())).thenAnswer((_) async {});
    when(() => customers.update(any())).thenAnswer((_) async {});
    when(() => appointments.ofCustomer(any())).thenAnswer((_) async => []);
    when(() => offers.ofCustomer(any())).thenAnswer((_) async => []);
    registerFallbackValue(DateTime(2026));
    when(() => reports.numbers(any(), any())).thenAnswer(
      (_) async => const PeriodNumbers(appointments: 0, offers: 0, closed: 0),
    );
    when(() => reports.lastLogs(any())).thenAnswer((_) async => []);
    when(() => requests.mine(any())).thenAnswer((_) async => []);
    when(() => requests.read(any())).thenAnswer(
      (call) async => requestOf('${call.positionalArguments.single}'),
    );
    when(() => requests.matching(any())).thenAnswer((_) async => []);
    when(() => requests.add(any(), any())).thenAnswer((_) async {});
    when(() => requests.update(any(), any())).thenAnswer((_) async {});
    when(() => requests.changeStatus(any(), any())).thenAnswer((_) async {});
    when(() => notifications.send(any())).thenAnswer((_) async {});
    when(() => notifications.unreadCount(any()))
        .thenAnswer((_) => unread.stream);
    when(() => notifications.list(any(), after: any(named: 'after')))
        .thenAnswer((_) async => const ResultPage([]));
    registerFallbackValue(const PropertyFilter());
    when(() => properties.search(any(), after: any(named: 'after')))
        .thenAnswer((_) async => const ResultPage([]));
    when(properties.latest).thenAnswer((_) async => []);
    when(() => favorites.contains(any(), any())).thenAnswer((_) async => false);
    when(() => favorites.list(any(), after: any(named: 'after')))
        .thenAnswer((_) async => const ResultPage([]));
    when(() => favorites.add(any(), any())).thenAnswer((_) async {});
    when(() => favorites.remove(any(), any())).thenAnswer((_) async {});
    when(properties.newId).thenReturn('10000001');
    when(() => properties.count(any(), any())).thenAnswer((_) async => 0);
    when(() => properties.ofOwner(any())).thenAnswer((_) async => []);
    when(() => properties.read(any())).thenAnswer(
      (call) async => propertyOf('${call.positionalArguments.single}'),
    );
    when(() => properties.readDetails(any()))
        .thenAnswer((_) async => detailsOfProperty);
    when(() => properties.history(any())).thenAnswer((_) async => []);
    when(
      () => properties.portfolio(
        any(),
        statuses: any(named: 'statuses'),
        after: any(named: 'after'),
      ),
    ).thenAnswer((_) async => const ResultPage([]));
    when(
      () => properties.create(
        id: any(named: 'id'),
        agent: any(named: 'agent'),
        content: any(named: 'content'),
        details: any(named: 'details'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => properties.update(
        any(),
        actor: any(named: 'actor'),
        content: any(named: 'content'),
        details: any(named: 'details'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => properties.changeStatus(
        any(),
        any(),
        actor: any(named: 'actor'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async {});
    when(() => photos.all(any())).thenAnswer((_) async => []);
    when(
      () => photos.add(
        any(),
        any(),
        others: any(named: 'others'),
        coverThumb: any(named: 'coverThumb'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => photos.arrange(
        any(),
        any(),
        removed: any(named: 'removed'),
        coverThumb: any(named: 'coverThumb'),
      ),
    ).thenAnswer((_) async {});
    when(connectivity.ensureOnline).thenAnswer((_) async {});
    when(connectivity.isOnline).thenAnswer((_) async => true);
    when(() => connectivity.onlineChanges).thenAnswer((_) => online.stream);
    when(() => users.watch(any())).thenAnswer((_) => _watch());
    whenCreate().thenAnswer((_) async {
      emit(UserFound(userOf(ayse)));
    });
    when(() => cache.clear(isInUse: any(named: 'isInUse')))
        .thenAnswer((_) async {});
  }

  final auth = MockAuthService();
  final connectivity = MockConnectivityService();
  final users = MockUserRepository();
  final roles = MockRoleRepository();
  final locations = MockLocationRepository();
  final offices = MockOfficeRepository();
  final invitations = MockInvitationRepository();
  final agents = MockAgentRepository();
  final owners = MockOwnerRepository();
  final properties = MockPropertyRepository();
  final photos = MockPhotoRepository();
  final features = MockFeatureRepository();
  final favorites = MockFavoriteRepository();
  final appointments = MockAppointmentRepository();
  final offers = MockOfferRepository();
  final customers = MockCustomerRepository();
  final requests = MockRequestRepository();
  final reports = MockReportRepository();
  final notifications = MockNotificationRepository();

  /// Number of unread notifications.
  final unread = StreamController<int>.broadcast();
  final cache = MockLocalCacheRepository();
  final images = MockImageService();
  final mail = MockMailService();
  final settings = MockSettingsService();

  late final themes = ThemeProvider(settings);

  late final dependencies = AppDependencies(
    auth: auth,
    connectivity: connectivity,
    images: images,
    mail: mail,
    users: users,
    roles: roles,
    locations: locations,
    offices: offices,
    invitations: invitations,
    agents: agents,
    owners: owners,
    properties: properties,
    photos: photos,
    features: features,
    favorites: favorites,
    appointments: appointments,
    offers: offers,
    customers: customers,
    requests: requests,
    reports: reports,
    notifications: notifications,
    cache: cache,
  );

  /// Like a build without a mail server, unless [result] says otherwise.
  void whenMailed(MailResult result) {
    when(() => mail.isEnabled).thenReturn(result != MailResult.disabled);
    when(() => mail.sendInvitation(any())).thenAnswer((_) async => result);
  }

  final accounts = StreamController<AuthAccount?>();
  final online = StreamController<bool>();

  StreamController<UserDocument>? _documents;
  UserDocument? _latest;

  bool get isDocumentWatched => _documents?.hasListener ?? false;

  /// Changes the user document. Like Firestore, a later listener starts with
  /// the latest value.
  void emit(UserDocument document) {
    _latest = document;
    _documents?.add(document);
  }

  void emitError(Object error) => _documents!.addError(error);

  Stream<UserDocument> _watch() {
    // The callback gives `cancel` a future that widget tests can complete.
    final documents = StreamController<UserDocument>(onCancel: () async {});
    if (_latest case final latest?) documents.add(latest);
    return (_documents = documents).stream;
  }

  late final session = SessionProvider(
    auth: auth,
    connectivity: connectivity,
    users: users,
    cache: cache,
  );

  When<Future<void>> whenCreate() => when(
    () => users.create(
      account: any(named: 'account'),
      accountType: any(named: 'accountType'),
      fullName: any(named: 'fullName'),
      phone: any(named: 'phone'),
    ),
  );
}
