import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/firebase_options.dart';

const _useFirebaseEmulator = bool.fromEnvironment(
  'USE_FIREBASE_EMULATOR',
  defaultValue: false,
);

const _firebaseEmulatorHost = String.fromEnvironment(
  'FIREBASE_EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase is currently configured for Android only.
  // Other platforms retain the existing mock-backed development workflow.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    if (_useFirebaseEmulator) {
      await FirebaseAuth.instance.useAuthEmulator(_firebaseEmulatorHost, 9099);

      FirebaseFirestore.instance.useFirestoreEmulator(
        _firebaseEmulatorHost,
        8081,
      );
    }
  } else if (_useFirebaseEmulator) {
    throw UnsupportedError(
      'Firebase emulator integration is currently configured for Android only.',
    );
  }

  runApp(const ProviderScope(child: CampusLostApp()));
}
