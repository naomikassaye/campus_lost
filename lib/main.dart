import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/firebase_options.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/data/firestore_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';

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

  final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  if (isAndroid) {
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

  runApp(
    ProviderScope(
      overrides: isAndroid
          ? [
              itemRepositoryProvider.overrideWith(
                (ref) => CachedItemRepository(
                  FirestoreItemRepository(ref.watch(firestoreProvider)),
                  ref.watch(itemLocalDataSourceProvider),
                ),
              ),
            ]
          : const [],
      child: const CampusLostApp(),
    ),
  );
}
