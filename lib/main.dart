import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'app_providers.dart';
import 'firebase_options.dart';
import 'providers/theme_provider.dart';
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
import 'services/settings_service.dart';

/// AR-30: `--dart-define=USE_EMULATOR=true` selects the local emulators.
const _useEmulator = bool.fromEnvironment('USE_EMULATOR');

/// K36: The address of `tool/mailer`. Without it no e-mail is sent.
const _mailServer = String.fromEnvironment('MAIL_SERVER_URL');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  final themes = ThemeProvider(SettingsService(SharedPreferencesAsync()));
  await themes.load();
  runApp(PortfoyCepApp(themes: themes, initialize: _initialize));
}

Future<AppDependencies> _initialize() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Verification and password reset e-mails are sent in Turkish.
  await FirebaseAuth.instance.setLanguageCode('tr');

  if (_useEmulator) {
    // Ports match firebase.json. On an Android virtual device the plugins
    // turn localhost into 10.0.2.2, the address of the computer.
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
  }

  final firestore = FirebaseFirestore.instance;
  final auth = AuthService(FirebaseAuth.instance);
  final properties = PropertyRepository(firestore);
  return AppDependencies(
    auth: auth,
    mail: MailService(
      http.Client(),
      server: _mailServer.isEmpty ? null : Uri.parse(_mailServer),
      readToken: auth.idToken,
    ),
    connectivity: ConnectivityService(Connectivity()),
    images: ImageService(ImagePicker()),
    users: UserRepository(firestore),
    roles: RoleRepository(firestore),
    locations: LocationRepository(firestore),
    offices: OfficeRepository(firestore),
    invitations: InvitationRepository(firestore),
    agents: AgentRepository(firestore),
    owners: OwnerRepository(firestore),
    properties: properties,
    photos: PhotoRepository(firestore),
    features: FeatureRepository(firestore),
    favorites: FavoriteRepository(firestore),
    appointments: AppointmentRepository(firestore),
    offers: OfferRepository(firestore, properties),
    customers: CustomerRepository(firestore),
    requests: RequestRepository(firestore),
    reports: ReportRepository(firestore),
    notifications: NotificationRepository(firestore),
    cache: LocalCacheRepository(firestore),
  );
}
