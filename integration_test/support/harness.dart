// Shared setup for device tests. Development flavour and local emulators only.
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/core/config/app_environment.dart';
import 'package:campus_lost/core/config/app_environment_provider.dart';
import 'package:campus_lost/core/firebase/firebase_storage_instance.dart';
import 'package:campus_lost/core/router/app_router.dart';
import 'package:campus_lost/features/auth/data/firebase_auth_repository.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/firestore_item_repository.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_local_data_source.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/data/firebase_report_photo_repository.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

const password = 'password123';

// A synthetic 1x1 PNG.
const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJ'
    'AAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
const _project = AppEnvironment.developmentProjectId;
const _host = AppEnvironment.emulatorHost;

/// Connects to the emulators once and removes all emulator data.
Future<void> startHarness() async {
  // Refuses to run against anything but the local emulators.
  if (appFlavor != 'development') {
    throw StateError('Run integration tests with --flavor development.');
  }

  if (!const bool.fromEnvironment('WIPE_EMULATORS')) {
    throw StateError(
      'These tests delete all local Auth and Firestore emulator data. '
      'Use disposable emulators and pass --dart-define=WIPE_EMULATORS=true.',
    );
  }
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(name: '[DEFAULT]', demoProjectId: _project);
    await FirebaseAuth.instance.useAuthEmulator(
      _host,
      AppEnvironment.authEmulatorPort,
    );
    FirebaseFirestore.instance.useFirestoreEmulator(
      _host,
      AppEnvironment.firestoreEmulatorPort,
    );
    await campusStorage().useStorageEmulator(
      _host,
      AppEnvironment.storageEmulatorPort,
    );
  }
  await FirebaseAuth.instance.signOut();
  await _send(
    'DELETE',
    'http://$_host:${AppEnvironment.authEmulatorPort}'
        '/emulator/v1/projects/$_project/accounts',
  );
  await _send(
    'DELETE',
    'http://$_host:${AppEnvironment.firestoreEmulatorPort}'
        '/emulator/v1/projects/$_project/databases/(default)/documents',
  );
}

Future<String> _send(String method, String url, [Object? body]) async {
  final client = HttpClient();
  try {
    final request = await client.openUrl(method, Uri.parse(url));
    request.headers.set('authorization', 'Bearer owner');
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();
    if (response.statusCode >= 300) {
      throw StateError('$method $url: ${response.statusCode} $text');
    }
    return text;
  } finally {
    client.close();
  }
}

/// Creates a synthetic verified account and returns its UID. Ends signed out.
Future<String> createUser(
  String email,
  String fullName, {
  bool custodian = false,
}) async {
  final auth = FirebaseAuthRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
  );
  final user = await auth.register(
    fullName: fullName,
    email: email,
    password: password,
  );
  await _send(
    'POST',
    'http://$_host:${AppEnvironment.authEmulatorPort}'
        '/identitytoolkit.googleapis.com/v1/projects/$_project/accounts:update',
    {
      'localId': user.id,
      'emailVerified': true,
      if (custodian) 'customAttributes': jsonEncode({'custodian': true}),
    },
  );
  // A new sign-in gets a verified token and creates the profile.
  await auth.signOut();
  await auth.signIn(email: email, password: password);
  await auth.signOut();
  return user.id;
}

/// Opens the verification link that the Auth emulator "sent" to [email].
Future<void> verifyThroughEmailLink(String email) async {
  final response = await _send(
    'GET',
    'http://$_host:${AppEnvironment.authEmulatorPort}'
        '/emulator/v1/projects/$_project/oobCodes',
  );
  final codes = (jsonDecode(response) as Map<String, dynamic>)['oobCodes'];
  final code = (codes as List).cast<Map<String, dynamic>>().lastWhere(
    (entry) =>
        entry['email'] == email && entry['requestType'] == 'VERIFY_EMAIL',
  );
  final link = Uri.parse(code['oobLink'] as String).replace(host: _host);
  await _send('GET', link.toString());
}

/// Saves a report as [email] through the real repository and rules.
Future<ItemReport> seedItem(
  String email, {
  required String title,
  String location = '6 Kilo',
  ReportType type = ReportType.found,
}) async {
  final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
    email: email,
    password: password,
  );
  // New Found reports must reference a photo the reporter uploaded.
  final photo = type == ReportType.found
      ? await FirebaseReportPhotoRepository(campusStorage())
            .upload(credential.user!.uid, XFile.fromData(base64Decode(_png)))
      : null;
  final item = await FirestoreItemRepository(FirebaseFirestore.instance).add(
    ItemReport(
      id: '',
      type: type,
      title: title,
      description: 'Synthetic integration test item.',
      category: ItemCategory.keys,
      location: location,
      handoverPoint: type == ReportType.found ? 'Guard desk' : null,
      imageUrl: photo,
      reporterId: credential.user!.uid,
      createdAt: DateTime.now(),
      status: ItemStatus.open,
    ),
  );
  await FirebaseAuth.instance.signOut();
  return item;
}

/// Starts the app. Local caches and drafts stay in memory for isolation.
Future<void> pumpApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  final drafts = <String, ReportDraftRow>{};
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        appEnvironmentProvider.overrideWithValue(AppEnvironment.development),
        itemLocalDataSourceProvider.overrideWithValue(
          InMemoryItemLocalDataSource(),
        ),
        reportDraftLocalDataSourceProvider.overrideWith(
          (ref) => InMemoryReportDraftStorage(
            drafts,
            ref.watch(currentUserProvider)?.id,
          ),
        ),
        ...overrides,
      ],
      child: const CampusLostApp(),
    ),
  );
}

/// Pumps until [finder] matches. Real network calls need real time.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      throw TestFailure('Timed out waiting for $finder');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await waitFor(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> typeInto(WidgetTester tester, Finder finder, String text) async {
  await waitFor(tester, finder);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> signInThroughUi(
  WidgetTester tester,
  String email, [
  String secret = password,
]) async {
  await typeInto(tester, find.byKey(const Key('auth-email')), email);
  await typeInto(tester, find.byKey(const Key('auth-password')), secret);
  await tapOn(tester, find.byKey(const Key('auth-submit')));
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

Future<void> goTo(WidgetTester tester, String location) async {
  containerOf(tester).read(routerProvider).go(location);
  await tester.pump(const Duration(milliseconds: 500));
}
