import 'dart:io';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:image_picker/image_picker.dart';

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
import 'package:campus_lost/features/report_item/data/local/pending_submission_store.dart';
import 'support/harness.dart' show verifyThroughEmailLink;

Future<void> _deleteEmulatorDocument(String collection, String id) async {
  if (appFlavor != 'development' ||
      Firebase.app().options.projectId != AppEnvironment.developmentProjectId) {
    throw StateError('Cleanup requires the development Firebase emulator.');
  }

  if (collection != 'items' && collection != 'users') {
    throw ArgumentError('Unsupported cleanup collection: $collection');
  }

  final uri = Uri(
    scheme: 'http',
    host: AppEnvironment.emulatorHost,
    port: AppEnvironment.firestoreEmulatorPort,
    pathSegments: [
      'v1',
      'projects',
      AppEnvironment.developmentProjectId,
      'databases',
      '(default)',
      'documents',
      collection,
      id,
    ],
  );

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);

  try {
    final request = await client.deleteUrl(uri);
    request.headers.set('authorization', 'Bearer owner');

    final response = await request.close().timeout(const Duration(seconds: 15));

    final body = await response.transform(utf8.decoder).join();

    if (response.statusCode != 200 &&
        response.statusCode != 204 &&
        response.statusCode != 404) {
      throw StateError(
        'Emulator document cleanup failed: '
        '${response.statusCode} $body',
      );
    }
  } finally {
    client.close(force: true);
  }
}

class _FixtureImagePicker implements ImagePickerService {
  _FixtureImagePicker(this.file);

  final File file;

  @override
  Future<XFile?> pickImage(ReportImageSource source) async {
    return XFile(file.path);
  }
}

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

Future<void> _pumpApp(
  WidgetTester tester,
  AppDatabase database, {
  ImagePickerService? imagePicker,
}) async {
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
        if (imagePicker != null)
          imagePickerServiceProvider.overrideWithValue(imagePicker),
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
  final user = _container(tester).read(currentUserProvider);
  if (user != null && !user.isEmailVerified) {
    await verifyThroughEmailLink(email);
    await _tap(tester, find.text('I have verified my email'));
    await _waitUntil(
      tester,
      () =>
          _container(tester).read(currentUserProvider)?.isEmailVerified ==
          true,
      'verified user',
    );
  }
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

      final photoBytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1Pe'
        'AAAADElEQVR4nGMwnnkGAAKbAZnxMlgqAAAAAElFTkSuQmCC',
      );

      final fixturePhoto = File('${directory.path}/fixture.png');
      await fixturePhoto.writeAsBytes(photoBytes);

      String? savedPhotoPath;
      String? testUserId;
      final createdItemIds = <String>{};
      final uploadedPhotoPaths = <String>{};

      final stamp = DateTime.now().millisecondsSinceEpoch;

      final email = 'offline$stamp@aau.edu.et';
      final cachedTitle = 'Cached calculator $stamp';
      final draftTitle = 'Found notebook $stamp';
      const draftDescription = 'Blue notebook with lined pages';
      const draftLocation = 'Main library';
      const handoverPoint = 'Campus security office';

      AppDatabase? database;

      try {
        // Phase 1: use the real application and an isolated
        // file-backed database.
        final initialDatabase = AppDatabase.forFile(databaseFile);

        database = initialDatabase;

        await _pumpApp(
          tester,
          initialDatabase,
          imagePicker: _FixtureImagePicker(fixturePhoto),
        );
        await _register(tester, email);

        final firstContainer = _container(tester);
        final user = firstContainer.read(currentUserProvider)!;

        final uid = user.id;
        testUserId = uid;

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

        createdItemIds.add(cachedItem.id);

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

        // Phase 3: create a found report with a photo while
        // Firestore connectivity is unavailable.
        await _go(tester, AppRoutes.report);
        await _waitFor(tester, _field('Item Name'));

        firstContainer
            .read(reportItemProvider.notifier)
            .setReportType(ReportType.found);

        await _type(tester, _field('Item Name'), draftTitle);
        await _type(tester, _field('Description'), draftDescription);

        await _tap(tester, find.byType(DropdownButtonFormField<ItemCategory>));

        await _tap(tester, find.text(ItemCategory.keys.label).last);

        await _type(tester, _field('Location'), draftLocation);

        await _type(tester, _field('Handover Point'), handoverPoint);

        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump();

        await _tap(tester, find.text('Add image'));
        await _tap(tester, find.text('Choose from gallery'));

        await _waitFor(tester, find.text('Photo selected successfully.'));

        final firstStorage = firstContainer.read(
          reportDraftLocalDataSourceProvider,
        );

        final selectedImage = firstContainer
            .read(reportItemProvider)
            .selectedImage;

        expect(selectedImage, isNotNull);

        final persistentPhoto = File(selectedImage!.path);

        savedPhotoPath = persistentPhoto.path;

        expect(persistentPhoto.path, isNot(fixturePhoto.path));
        expect(await persistentPhoto.exists(), isTrue);
        expect(await persistentPhoto.readAsBytes(), orderedEquals(photoBytes));

        // Finish any pending automatic draft saves before testing
        // the explicit Save Draft interaction.
        await tester.pump(const Duration(milliseconds: 800));

        final automaticallySaved = await firstStorage.load();

        expect(automaticallySaved, isNotNull);
        expect(automaticallySaved!.imagePath, persistentPhoto.path);

        // Remove only the persisted database row as test setup.
        // Keep the populated form and its actual photo file.
        // This ensures an existing auto-saved row cannot satisfy
        // the subsequent Save Draft assertion.
        await firstStorage.clear();

        await tester.pump(const Duration(milliseconds: 800));

        expect(await firstStorage.load(), isNull);
        expect(await persistentPhoto.exists(), isTrue);

        // Exercise the actual UI button. Do not call saveDraftNow()
        // directly from this test.
        await _tap(tester, find.text('Save Draft'));

        await _waitFor(tester, find.text('Draft saved successfully.'));

        final savedDraft = await firstStorage.load();

        expect(savedDraft, isNotNull);
        expect(savedDraft!.title, draftTitle);
        expect(savedDraft.description, draftDescription);
        expect(savedDraft.location, draftLocation);
        expect(savedDraft.category, ItemCategory.keys.name);
        expect(savedDraft.reportType, ReportType.found.name);
        expect(savedDraft.handoverPoint, handoverPoint);
        expect(savedDraft.imagePath, persistentPhoto.path);

        // Remove the original picker fixture to prove the restored
        // draft depends on its own persistent copy.
        await fixturePhoto.delete();

        expect(await persistentPhoto.exists(), isTrue);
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

        // Verify cached Feed access after reopening the database.
        await _go(tester, AppRoutes.feed);
        await _waitFor(tester, find.text(cachedTitle));

        final restoredItems = await secondContainer.read(itemsProvider.future);

        expect(restoredItems.any((item) => item.id == cachedItem.id), isTrue);

        // Verify the actual form restores its draft and photo.
        await _go(tester, AppRoutes.report);

        await _waitUntil(tester, () {
          final state = secondContainer.read(reportItemProvider);

          return state.title == draftTitle &&
              state.selectedImage != null &&
              !state.isPickingImage;
        }, 'restored draft and photo');

        final restored = secondContainer.read(reportItemProvider);

        expect(restored.title, draftTitle);
        expect(restored.description, draftDescription);
        expect(restored.location, draftLocation);
        expect(restored.category, ItemCategory.keys);
        expect(restored.reportType, ReportType.found);
        expect(restored.handoverPoint, handoverPoint);

        expect(restored.selectedImage, isNotNull);

        final recoveredPhoto = restored.selectedImage!;

        expect(recoveredPhoto.path, savedPhotoPath);
        expect(await File(recoveredPhoto.path).exists(), isTrue);
        expect(await recoveredPhoto.readAsBytes(), orderedEquals(photoBytes));

        await _waitFor(tester, find.text('Remove image'));
        expect(find.text('Unable to display this image.'), findsNothing);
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

        for (final document in result.docs) {
          createdItemIds.add(document.id);

          final imageUrl = document.data()['imageUrl'];
          if (imageUrl is String && imageUrl.isNotEmpty) {
            uploadedPhotoPaths.add(imageUrl);
          }
        }

        expect(result.docs, hasLength(1));

        final submitted = result.docs.single.data();

        expect(submitted['reporterId'], uid);
        expect(submitted['title'], draftTitle);
        expect(submitted['description'], draftDescription);
        expect(submitted['location'], draftLocation);
        expect(submitted['category'], ItemCategory.keys.name);
        expect(submitted['type'], ReportType.found.name);
        expect(submitted['handoverPoint'], handoverPoint);

        final uploadedPhotoPath = submitted['imageUrl'];

        expect(uploadedPhotoPath, isA<String>());

        final storagePath = uploadedPhotoPath as String;

        expect(
          storagePath,
          matches(RegExp('^item-photos/${RegExp.escape(uid)}/[a-f0-9]{32}\$')),
        );

        // Read the actual uploaded object from the Storage emulator.
        final uploadedBytes = await campusStorage()
            .ref(storagePath)
            .getData(5 * 1024 * 1024)
            .timeout(const Duration(seconds: 30));

        expect(uploadedBytes, isNotNull);

        expect(uploadedBytes!, orderedEquals(photoBytes));
        // A successfully submitted draft must be removed.
        final clearedDraft = await secondContainer
            .read(reportDraftLocalDataSourceProvider)
            .load();

        expect(clearedDraft, isNull);
      } finally {
        final cleanupErrors = <String>[];

        Future<void> cleanup(
          String description,
          Future<void> Function() action,
        ) async {
          try {
            await action();
          } catch (error) {
            cleanupErrors.add('$description: $error');
          }
        }

        // Reconnect before performing remote cleanup.
        await cleanup('Restore Firestore connectivity', () async {
          await firestore.enableNetwork();
        });

        await cleanup('Dispose application widget tree', () async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        });

        final auth = FirebaseAuth.instance;
        final currentUser = auth.currentUser;

        // Registration may have completed before an earlier assertion failed.
        if (currentUser?.email == email) {
          testUserId ??= currentUser!.uid;
        }

        final cleanupUid = testUserId;

        if (cleanupUid != null) {
          // Find a partially recorded submission before clearing local state.
          await cleanup('Read pending submission', () async {
            final pending = await SharedPreferencesPendingSubmissionStore()
                .load(cleanupUid);

            if (pending != null) {
              createdItemIds.add(pending.id);

              final imageUrl = pending.imageUrl;
              if (imageUrl != null) {
                uploadedPhotoPaths.add(imageUrl);
              }
            }
          });

          // Discover any reports created by this unique test account
          // before an earlier assertion failed.
          if (auth.currentUser?.uid == cleanupUid &&
              auth.currentUser?.email == email) {
            await cleanup('Find remaining test reports', () async {
              final documents = await firestore
                  .collection('items')
                  .where('reporterId', isEqualTo: cleanupUid)
                  .get(const GetOptions(source: Source.server))
                  .timeout(const Duration(seconds: 30));

              for (final document in documents.docs) {
                createdItemIds.add(document.id);

                final imageUrl = document.data()['imageUrl'];

                if (imageUrl is String && imageUrl.isNotEmpty) {
                  uploadedPhotoPaths.add(imageUrl);
                }
              }
            });
          }

          // Delete only photo references belonging to the test account.
          // The account must remain authenticated until this is complete.
          for (final path in uploadedPhotoPaths) {
            await cleanup('Delete test photo $path', () async {
              final expectedPath = RegExp(
                '^item-photos/${RegExp.escape(cleanupUid)}'
                '/[a-f0-9]{32}\$',
              );

              if (!expectedPath.hasMatch(path)) {
                throw StateError(
                  'Refusing to delete an unexpected photo path.',
                );
              }

              try {
                await campusStorage()
                    .ref(path)
                    .delete()
                    .timeout(const Duration(seconds: 30));
              } on FirebaseException catch (error) {
                if (error.code != 'object-not-found') {
                  rethrow;
                }
              }
            });
          }

          // Firestore documents require emulator administrative access
          // because application security rules prohibit client deletion.
          for (final itemId in createdItemIds) {
            await cleanup('Delete test report $itemId', () async {
              await _deleteEmulatorDocument('items', itemId);
            });
          }

          await cleanup('Delete test user profile', () async {
            await _deleteEmulatorDocument('users', cleanupUid);
          });

          await cleanup('Clear pending submission', () async {
            await SharedPreferencesPendingSubmissionStore().clear(cleanupUid);
          });

          // Never delete an account unless it matches this test.
          await cleanup('Delete test authentication account', () async {
            final user = auth.currentUser;

            if (user == null || user.uid != cleanupUid || user.email != email) {
              throw StateError(
                'Unable to confirm the authenticated test account.',
              );
            }

            await user.delete().timeout(const Duration(seconds: 30));
          });
        }

        await cleanup('Sign out', () async {
          await auth.signOut();
        });

        await cleanup('Close local database', () async {
          await database?.close();
        });

        await cleanup('Delete persistent local photo', () async {
          final path = savedPhotoPath;

          if (path != null) {
            final savedPhoto = File(path);

            if (await savedPhoto.exists()) {
              await savedPhoto.delete();
            }
          }
        });

        await cleanup('Delete temporary directory', () async {
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        });

        if (cleanupErrors.isNotEmpty) {
          throw TestFailure(
            'Integration cleanup failed:\n${cleanupErrors.join('\n')}',
          );
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 8)),
  );
}
