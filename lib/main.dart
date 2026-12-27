import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/core/config/app_environment.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/core/config/app_environment_provider.dart';
import 'package:campus_lost/core/firebase/firebase_storage_instance.dart';
import 'package:campus_lost/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final environment = AppEnvironment.resolve(
    isAndroid: isAndroid,
    flavor: appFlavor,
    hasLegacyEmulatorFlag: const bool.hasEnvironment('USE_FIREBASE_EMULATOR'),
    hasEmulatorHostOverride: const bool.hasEnvironment(
      'FIREBASE_EMULATOR_HOST',
    ),
  );

  if (isAndroid) {
    if (environment.usesEmulators) {
      await Firebase.initializeApp(
        name: '[DEFAULT]',
        demoProjectId: AppEnvironment.developmentProjectId,
      );

      await FirebaseAuth.instance.useAuthEmulator(
        AppEnvironment.emulatorHost,
        AppEnvironment.authEmulatorPort,
      );

      FirebaseFirestore.instance.useFirestoreEmulator(
        AppEnvironment.emulatorHost,
        AppEnvironment.firestoreEmulatorPort,
      );
      await campusStorage().useStorageEmulator(
        AppEnvironment.emulatorHost,
        AppEnvironment.storageEmulatorPort,
      );
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    if (kDebugMode) {
      debugPrint(
        'Environment: ${environment.name}, '
        'Firebase project: ${Firebase.app().options.projectId}',
      );
    }
  }

  final recoveredPhoto = isAndroid ? await recoverLostReportPhoto() : null;

  runApp(
    ProviderScope(
      overrides: [
        appEnvironmentProvider.overrideWithValue(environment),
        recoveredReportPhotoProvider.overrideWithValue(
          RecoveredPhotoInbox(recoveredPhoto),
        ),
      ],
      child: const CampusLostApp(),
    ),
  );
}
