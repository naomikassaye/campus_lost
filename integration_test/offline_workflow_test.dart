import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/core/config/app_environment.dart';
import 'package:campus_lost/core/config/app_environment_provider.dart';
import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/firebase/firebase_storage_instance.dart';
import 'package:campus_lost/core/router/app_router.dart';
import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/data/local/drift_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

Future<void> _waitUntil(
  WidgetTester tester,
  bool Function() condition,
  String description,
) async {
  final deadline = DateTime.now().add(const Duration(seconds: 60));

  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('Timed out waiting for $description');
    }

    await tester.pump(const Duration(milliseconds: 200));
  }

  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  await _waitUntil(
    tester,
    () => finder.evaluate().isNotEmpty,
    finder.toString(),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _type(WidgetTester tester, Finder finder, String value) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.enterText(finder.first, value);
  await tester.pump(const Duration(milliseconds: 300));
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(CampusLostApp)));

Future<void> _go(WidgetTester tester, String route) async {
  _container(tester).read(routerProvider).go(route);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _pumpApp(WidgetTester tester, AppDatabase database) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        appEnvironmentProvider.overrideWithValue(AppEnvironment.development),
        itemLocalDataSourceProvider.overrideWithValue(
          DriftItemLocalDataSource(database),
        ),
        reportDraftDatabaseProvider.overrideWithValue(database),
        recoveredReportPhotoProvider.overrideWithValue(
          RecoveredPhotoInbox(null),
        ),
      ],
      child: const CampusLostApp(),
    ),
  );
}

Future<void> _register(WidgetTester tester, String email) async {
  const password = 'Password123';

  await _waitFor(tester, find.byKey(const Key('auth-submit')));

  if (find.byKey(const Key('auth-name')).evaluate().isEmpty) {
    await _tap(tester, find.byKey(const Key('auth-toggle-mode')));
  }

  await _type(
    tester,
    find.byKey(const Key('auth-name')),
    'Offline Test Student',
  );

  await _type(tester, find.byKey(const Key('auth-email')), email);

  await _type(tester, find.byKey(const Key('auth-password')), password);

  await _type(tester, find.byKey(const Key('auth-confirm')), password);

  await _tap(tester, find.byKey(const Key('auth-submit')));

  await _waitUntil(
    tester,
    () => _container(tester).read(currentUserProvider) != null,
    'authenticated user',
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    if (appFlavor != 'development') {
      throw StateError('Run this test with --flavor development.');
    }

    if (Firebase.apps.isEmpty) {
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
    }

    await FirebaseFirestore.instance.enableNetwork();
    await FirebaseAuth.instance.signOut();
  });

  testWidgets(
    'Story 8: offline Feed, persistent draft and submission after reconnect',
    (tester) async {
      final firestore = FirebaseFirestore.instance;

      final directory = await Directory.systemTemp.createTemp(
        'campuslost_offline_integration_',
      );

      final databaseFile = File('${directory.path}/offline.sqlite');

      final stamp = DateTime.now().millisecondsSinceEpoch;

      final email = 'offline$stamp@aau.edu.et';
      final cachedTitle = 'Cached calculator $stamp';
      final draftTitle = 'Lost notebook $stamp';

      const draftDescription = 'Blue notebook with lined pages';
      const draftLocation = 'Main library';

      AppDatabase? database;

      try {
        // Phase 1: use the real application and an isolated
        // file-backed database.
        final initialDatabase = AppDatabase.forFile(databaseFile);

        database = initialDatabase;

        await _pumpApp(tester, initialDatabase);
        await _register(tester, email);

        final firstContainer = _container(tester);
        final user = firstContainer.read(currentUserProvider)!;

        final uid = user.id;

        // Seed an item through the real Firebase repository.
        final remote = firstContainer.read(remoteItemRepositoryProvider);

        final cachedItem = await remote.add(
          ItemReport(
            id: '',
            type: ReportType.lost,
            title: cachedTitle,
            description: 'Synthetic cached calculator',
            category: ItemCategory.calculators,
            location: '4 Kilo',
            reporterId: uid,
            createdAt: DateTime.now(),
            status: ItemStatus.open,
          ),
        );

        // Load the Feed online and populate the Drift cache.
        firstContainer.invalidate(itemsProvider);

        await _go(tester, AppRoutes.feed);
        await _waitFor(tester, find.text(cachedTitle));

        final cachedRows = await DriftItemLocalDataSource(initialDatabase)
            .readAll();

        expect(cachedRows.any((item) => item.id == cachedItem.id), isTrue);

        // Phase 2: simulate loss of Firestore connectivity.
        await firestore.disableNetwork();

        // The known server-only repository read must fail.
        await expectLater(remote.getAll(), throwsA(isA<NetworkException>()));

        firstContainer.invalidate(itemsProvider);

        final offlineItems = await firstContainer.read(itemsProvider.future);

        expect(offlineItems.any((item) => item.id == cachedItem.id), isTrue);

        await _waitFor(tester, find.text(cachedTitle));

        // Phase 3: enter and save a lost report while offline.
        await _go(tester, AppRoutes.report);
        await _waitFor(tester, _field('Item Name'));

        firstContainer
            .read(reportItemProvider.notifier)
            .setReportType(ReportType.lost);

        await _type(tester, _field('Item Name'), draftTitle);

        await _type(tester, _field('Description'), draftDescription);

        await _tap(tester, find.byType(DropdownButtonFormField<ItemCategory>));

        await _tap(tester, find.text(ItemCategory.keys.label).last);

        await _type(tester, _field('Location'), draftLocation);

        await _tap(tester, find.text('Save Draft'));

        final firstStorage = firstContainer.read(
          reportDraftLocalDataSourceProvider,
        );

        await _waitUntil(
          tester,
          () => !firstContainer.read(draftSaveFailedProvider),
          'successful draft save',
        );

        // Complete the save before closing the database.
        expect(
          await firstContainer.read(reportItemProvider.notifier).saveDraftNow(),
          isTrue,
        );

        final savedDraft = await firstStorage.load();

        expect(savedDraft, isNotNull);
        expect(savedDraft!.title, draftTitle);
        expect(savedDraft.description, draftDescription);
        expect(savedDraft.location, draftLocation);
        expect(savedDraft.category, ItemCategory.keys.name);
        expect(savedDraft.reportType, ReportType.lost.name);

        // Phase 4: remove the widget tree and close the
        // database. No report-provider state is retained.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        await initialDatabase.close();
        database = null;

        expect(await databaseFile.exists(), isTrue);

        // Reopen the SAME persisted file while offline.
        final reopenedDatabase = AppDatabase.forFile(databaseFile);

        database = reopenedDatabase;

        await _pumpApp(tester, reopenedDatabase);

        await _waitUntil(
          tester,
          () => _container(tester).read(currentUserProvider)?.id == uid,
          'restored authenticated session',
        );

        final secondContainer = _container(tester);

        // Verify that a fresh application/provider tree can
        // display the previously cached item while offline.
        await _go(tester, AppRoutes.feed);
        await _waitFor(tester, find.text(cachedTitle));

        final restoredItems = await secondContainer.read(itemsProvider.future);

        expect(restoredItems.any((item) => item.id == cachedItem.id), isTrue);

        // Verify that the actual form restores its draft.
        await _go(tester, AppRoutes.report);

        await _waitUntil(
          tester,
          () => secondContainer.read(reportItemProvider).title == draftTitle,
          'restored draft',
        );

        final restored = secondContainer.read(reportItemProvider);

        expect(restored.title, draftTitle);
        expect(restored.description, draftDescription);
        expect(restored.location, draftLocation);
        expect(restored.category, ItemCategory.keys);
        expect(restored.reportType, ReportType.lost);

        expect(find.text(draftTitle), findsWidgets);
        expect(find.text(draftDescription), findsWidgets);
        expect(find.text(draftLocation), findsWidgets);

        // Phase 5: reconnect and submit the recovered draft.
        await firestore.enableNetwork();

        await _tap(tester, find.text('Submit Report'));

        await _waitFor(
          tester,
          find.text('Your item report has been submitted successfully.'),
        );

        // Read from the actual Firestore server/emulator,
        // not from the SDK cache.
        final result = await firestore
            .collection('items')
            .where('title', isEqualTo: draftTitle)
            .get(const GetOptions(source: Source.server));

        expect(result.docs, hasLength(1));

        final submitted = result.docs.single.data();

        expect(submitted['reporterId'], uid);
        expect(submitted['title'], draftTitle);
        expect(submitted['description'], draftDescription);
        expect(submitted['location'], draftLocation);
        expect(submitted['category'], ItemCategory.keys.name);
        expect(submitted['type'], ReportType.lost.name);

        // A successfully submitted draft must be removed.
        final clearedDraft = await secondContainer
            .read(reportDraftLocalDataSourceProvider)
            .load();

        expect(clearedDraft, isNull);
      } finally {
        // Restore connectivity even if an assertion fails.
        await firestore.enableNetwork();

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        await database?.close();

        await FirebaseAuth.instance.signOut();

        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 8)),
  );
}
