import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'firebase_options.dart';

/// AR-30: `--dart-define=USE_EMULATOR=true` selects the local emulators.
const _useEmulator = bool.fromEnvironment('USE_EMULATOR');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  runApp(const PortfoyCepApp(initialize: _initializeFirebase));
}

Future<void> _initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Verification and password reset e-mails are sent in Turkish.
  await FirebaseAuth.instance.setLanguageCode('tr');

  if (_useEmulator) {
    // Ports match firebase.json. On an Android virtual device the plugins
    // turn localhost into 10.0.2.2, the address of the computer.
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
  }
}
