import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/core/config/app_environment.dart';
import 'package:campus_lost/core/config/app_environment_provider.dart';
import 'package:campus_lost/core/firebase/firebase_storage_instance.dart';
import 'package:campus_lost/core/router/app_router.dart';
import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

import 'support/harness.dart' show verifyThroughEmailLink;

/// The gallery needs a person, so the test supplies a tiny real PNG.
class _Picker implements ImagePickerService {
  @override
  Future<XFile?> pickImage(ReportImageSource source) async {
    final file = File('${Directory.systemTemp.path}/found.png');
    await file.writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
        'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
      ),
    );
    return XFile(file.path);
  }
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 150; i++) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finder.evaluate().isNotEmpty) return;
  }
  expect(finder, findsWidgets);
}

Future<void> _show(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
    await tester.drag(
      find.byType(Scrollable).hitTestable().first,
      const Offset(0, -250),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _show(tester, finder);
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _type(WidgetTester tester, Finder finder, String text) async {
  await _show(tester, finder);
  await tester.enterText(finder.first, text);
  await tester.pump(const Duration(milliseconds: 300));
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(CampusLostApp)));

Future<void> _authenticate(
  WidgetTester tester,
  String email, {
  required bool register,
}) async {
  const password = 'Password123';
  await _waitFor(tester, find.byKey(const Key('auth-submit')));

  final isRegisterForm = find
      .byKey(const Key('auth-name'))
      .evaluate()
      .isNotEmpty;
  if (isRegisterForm != register) {
    await _tap(tester, find.byKey(const Key('auth-toggle-mode')));
  }

  if (register) {
    await _type(tester, find.byKey(const Key('auth-name')), 'Test Student');
  }
  await _type(tester, find.byKey(const Key('auth-email')), email);
  await _type(tester, find.byKey(const Key('auth-password')), password);
  if (register) {
    await _type(tester, find.byKey(const Key('auth-confirm')), password);
  }
  await _tap(tester, find.byKey(const Key('auth-submit')));

  for (var i = 0; i < 150; i++) {
    await tester.pump(const Duration(milliseconds: 200));
    if (_container(tester).read(currentUserProvider) != null) break;
  }
  final user = _container(tester).read(currentUserProvider);
  if (user == null) fail('Sign in did not finish for $email');
  if (user.isEmailVerified) return;

  await verifyThroughEmailLink(email);
  await _tap(tester, find.text('I have verified my email'));
  for (var i = 0; i < 150; i++) {
    await tester.pump(const Duration(milliseconds: 200));
    if (_container(tester).read(currentUserProvider)?.isEmailVerified == true) {
      return;
    }
  }
  fail('Verification did not finish for $email');
}

Future<void> _signOut(WidgetTester tester) async {
  await _container(tester).read(authControllerProvider.notifier).signOut();
  await _waitFor(tester, find.byKey(const Key('auth-submit')));
}

Future<void> _go(WidgetTester tester, String route) async {
  _container(tester).read(routerProvider).go(route);
  await tester.pump(const Duration(seconds: 1));
}

Future<QueryDocumentSnapshot<Map<String, dynamic>>> _saved(
  WidgetTester tester,
  String title,
  String type,
) async {
  for (var i = 0; i < 100; i++) {
    final result = await FirebaseFirestore.instance
        .collection('items')
        .where('title', isEqualTo: title)
        .get();
    for (final document in result.docs) {
      if (document.data()['type'] == type) return document;
    }
    await tester.pump(const Duration(milliseconds: 300));
  }
  fail('No $type report was saved. Look for an error on the screen.');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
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
    await FirebaseAuth.instance.signOut();
  });

  testWidgets('Story 4: linked report shows a possible match', (tester) async {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final ownerEmail = 'owner$stamp@aau.edu.et';
    final finderEmail = 'finder$stamp@aau.edu.et';
    final title = 'Keys $stamp';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appEnvironmentProvider.overrideWithValue(AppEnvironment.development),
          recoveredReportPhotoProvider.overrideWithValue(
            RecoveredPhotoInbox(null),
          ),
          imagePickerServiceProvider.overrideWithValue(_Picker()),
        ],
        child: const CampusLostApp(),
      ),
    );

    // User A reports the lost item.
    await _authenticate(tester, ownerEmail, register: true);
    await _go(tester, AppRoutes.report);
    await _type(tester, _field('Item Name'), title);
    await _type(tester, _field('Description'), 'Silver keys on a blue ring');
    await _tap(tester, find.byType(DropdownButtonFormField<ItemCategory>));
    await _tap(tester, find.text(ItemCategory.keys.label).last);
    await _type(tester, _field('Location'), 'Main library');
    await _tap(tester, find.text('Submit Report'));
    final lost = await _saved(tester, title, 'lost');
    await _signOut(tester);

    // User B finds it.
    await _authenticate(tester, finderEmail, register: true);
    _container(tester)
        .read(routerProvider)
        .push(AppRoutes.itemDetails(lost.id));
    await _tap(tester, find.text('I found this'));
    await _tap(tester, find.text('Continue'));
    await _waitFor(tester, find.text('Linked to a lost report'));
    await _type(tester, _field('Description'), 'Found these near the desk');
    await _tap(tester, find.text('Add image'));
    await _tap(tester, find.text('Choose from gallery'));
    await _type(
      tester,
      find.byKey(const ValueKey('handoverPointField')),
      'Security office',
    );
    await _tap(tester, find.text('Submit Report'));
    final found = await _saved(tester, title, 'found');
    expect(found.data()['matchedItemId'], lost.id);
    await _signOut(tester);

    // User A sees the match and opens the found report.
    await _authenticate(tester, ownerEmail, register: false);
    await _go(tester, AppRoutes.feed);
    await _tap(tester, find.text('Activity').last);
    await _waitFor(tester, find.text('Possible match'));
    await _tap(tester, find.text('View found item: $title'));
    await _waitFor(tester, find.textContaining('Found these near the desk'));
  }, timeout: const Timeout(Duration(minutes: 8)));
}
