import 'dart:convert';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/data/in_memory_report_photo_repository.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/data/services/report_draft_image_storage.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_photo_provider.dart';
import 'package:campus_lost/features/report_item/presentation/report_item_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class FakeReportDraftStorage implements ReportDraftStorage {
  @override
  Future<void> save({
    required String reportType,
    required String title,
    required String description,
    String? category,
    required String location,
    required String handoverPoint,
    String? imagePath,
    String? matchedItemId,
  }) async {}

  @override
  Future<ReportDraftRow?> load() async => null;

  @override
  Future<void> clear() async {}
}

class FakeReportDraftImageStorage implements ReportDraftImageStorageService {
  @override
  Future<String> saveImage(XFile image) async => image.path;

  @override
  Future<void> deleteImage(String? imagePath) async {}

  @override
  Future<bool> imageExists(String? imagePath) async => false;
}

final reportDraftTestOverrides = [
  reportDraftLocalDataSourceProvider.overrideWith(
    (ref) => FakeReportDraftStorage(),
  ),
  reportDraftImageStorageProvider.overrideWith(
    (ref) => FakeReportDraftImageStorage(),
  ),
];

class _PhotoPicker implements ImagePickerService {
  _PhotoPicker(this.photo);
  final XFile? photo;

  @override
  Future<XFile?> pickImage(ReportImageSource source) async => photo;
}

class _RetryPhotoRepository extends InMemoryReportPhotoRepository {
  bool fail = true;
  int calls = 0;

  @override
  Future<String> upload(String ownerId, XFile photo) async {
    calls++;
    if (fail) {
      throw const NetworkException('Photo upload failed. Please retry.');
    }
    return super.upload(ownerId, photo);
  }
}

void main() {
  Widget createTestApp({ProviderContainer? container}) {
    if (container != null) {
      return UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ReportItemScreen()),
      );
    }

    return ProviderScope(
      overrides: [
        reportDraftLocalDataSourceProvider.overrideWith(
          (ref) => FakeReportDraftStorage(),
        ),
        reportDraftImageStorageProvider.overrideWith(
          (ref) => FakeReportDraftImageStorage(),
        ),
      ],
      child: const MaterialApp(home: ReportItemScreen()),
    );
  }

  Future<void> fillLostReport(WidgetTester tester) async {
    final textFields = find.byType(TextFormField);

    await tester.ensureVisible(textFields.at(0));
    await tester.enterText(textFields.at(0), 'Lost calculator');

    await tester.ensureVisible(textFields.at(1));
    await tester.enterText(
      textFields.at(1),
      'Black scientific calculator with a blue cover.',
    );

    await tester.ensureVisible(textFields.at(2));
    await tester.enterText(textFields.at(2), 'Computer Science Building');

    final categoryDropdown = find.byType(DropdownButtonFormField<ItemCategory>);

    tester.testTextInput.hide();
    await tester.pumpAndSettle();

    await tester.ensureVisible(categoryDropdown);
    await tester.pumpAndSettle();
    await tester.tap(categoryDropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calculators').last);
    await tester.pumpAndSettle();
  }

  group('ReportItemScreen', () {
    testWidgets('displays the report form', (tester) async {
      await tester.pumpWidget(createTestApp());

      expect(find.text('Report an Item'), findsOneWidget);
      expect(find.text('What would you like to report?'), findsOneWidget);
      expect(find.text('Lost Item'), findsOneWidget);
      expect(find.text('Found Item'), findsOneWidget);
      expect(find.text('Item Information'), findsOneWidget);
      expect(find.text('Submit Report'), findsOneWidget);
    });

    testWidgets('shows distinct image cancellation messages', (tester) async {
      final container = ProviderContainer(
        overrides: [
          ...reportDraftTestOverrides,
          imagePickerServiceProvider.overrideWithValue(_PhotoPicker(null)),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(container: container));

      await tester.ensureVisible(find.text('Add image'));
      await tester.tap(find.text('Add image'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Take a photo'));
      await tester.pumpAndSettle();

      expect(find.text('Camera capture cancelled.'), findsOneWidget);
      expect(container.read(reportItemProvider).selectedImage, isNull);

      await tester.ensureVisible(find.text('Add image'));
      await tester.tap(find.text('Add image'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();

      expect(find.text('Gallery selection cancelled.'), findsOneWidget);
      expect(find.text('Camera capture cancelled.'), findsNothing);
    });

    testWidgets('does not display handover field for Lost items', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());

      expect(find.text('Handover Point'), findsNothing);
    });

    testWidgets('displays handover field for Found items', (tester) async {
      await tester.pumpWidget(createTestApp());

      await tester.tap(find.text('Found Item'));
      await tester.pumpAndSettle();

      expect(find.text('Handover Point'), findsOneWidget);
    });

    testWidgets('hides handover field when switching back to Lost', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());

      await tester.tap(find.text('Found Item'));
      await tester.pumpAndSettle();

      expect(find.text('Handover Point'), findsOneWidget);

      await tester.tap(find.text('Lost Item'));
      await tester.pumpAndSettle();

      expect(find.text('Handover Point'), findsNothing);
    });

    testWidgets('shows validation errors when submitting an empty form', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());

      await tester.ensureVisible(find.text('Submit Report'));
      await tester.tap(find.text('Submit Report'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter the item name.'), findsOneWidget);
      expect(find.text('Please describe the item.'), findsOneWidget);
      expect(find.text('Please select a category.'), findsOneWidget);
      expect(find.text('Please enter the location.'), findsOneWidget);
    });

    testWidgets('does not require a handover point for Lost items', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());

      await tester.ensureVisible(find.text('Submit Report'));
      await tester.tap(find.text('Submit Report'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a handover point.'), findsNothing);
    });

    testWidgets('rejects a valid Found report without a photo', (tester) async {
      await tester.pumpWidget(createTestApp());

      await tester.tap(find.text('Found Item'));
      await tester.pumpAndSettle();

      final textFields = find.byType(TextFormField);

      await tester.ensureVisible(textFields.at(0));
      await tester.enterText(textFields.at(0), 'Calculator');

      await tester.ensureVisible(textFields.at(1));
      await tester.enterText(
        textFields.at(1),
        'Black scientific calculator with a blue cover.',
      );

      await tester.ensureVisible(textFields.at(2));
      await tester.enterText(textFields.at(2), 'Computer Science Building');

      await tester.ensureVisible(textFields.at(3));
      await tester.enterText(textFields.at(3), 'Main Security Office');

      final categoryDropdown = find.byType(
        DropdownButtonFormField<ItemCategory>,
      );

      tester.testTextInput.hide();
      await tester.pumpAndSettle();

      await tester.ensureVisible(categoryDropdown);
      await tester.pumpAndSettle();
      await tester.tap(categoryDropdown);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Calculators').last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Submit Report'));
      await tester.tap(find.text('Submit Report'));
      await tester.pumpAndSettle();

      expect(find.text('Please correct the errors in the form.'), findsNothing);
      expect(find.text('Please enter the item name.'), findsNothing);
      expect(find.text('Please describe the item.'), findsNothing);
      expect(find.text('Please select a category.'), findsNothing);
      expect(find.text('Please enter the location.'), findsNothing);

      expect(
        find.text('Please add a photo before continuing.'),
        findsOneWidget,
      );
    });

    testWidgets('submits a Lost report to the shared Feed repository', (
      tester,
    ) async {
      final repository = InMemoryItemRepository();

      final container = ProviderContainer(
        overrides: [
          ...reportDraftTestOverrides,
          currentUserProvider.overrideWithValue(
            const AuthUser(
              id: 'test-user-1',
              fullName: 'Test Student',
              email: 'test@aau.edu.et',
            ),
          ),
          itemRepositoryProvider.overrideWith((ref) => repository),
        ],
      );

      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(container: container));

      await container.read(itemsProvider.future);

      await fillLostReport(tester);

      await tester.ensureVisible(find.text('Submit Report'));
      await tester.tap(find.text('Submit Report'));
      await tester.pumpAndSettle();

      expect(
        find.text('Your item report has been submitted successfully.'),
        findsOneWidget,
      );

      final savedItems = await repository.getAll();

      expect(savedItems.length, 6);

      final submittedItem = savedItems.first;

      expect(submittedItem.id, startsWith('report-'));
      expect(submittedItem.title, 'Lost calculator');
      expect(
        submittedItem.description,
        'Black scientific calculator with a blue cover.',
      );
      expect(submittedItem.category, ItemCategory.calculators);
      expect(submittedItem.location, 'Computer Science Building');
      expect(submittedItem.type, ReportType.lost);
      expect(submittedItem.reporterId, 'test-user-1');
      expect(submittedItem.handoverPoint, isNull);
      expect(submittedItem.imageUrl, isNull);

      final feedItems = await container.read(itemsProvider.future);

      expect(feedItems.first.id, submittedItem.id);
      expect(feedItems.first.title, 'Lost calculator');

      expect(find.text('Lost calculator'), findsNothing);
    });

    testWidgets(
      'failed photo upload keeps form and retry saves photo reference',
      (tester) async {
        final repository = InMemoryItemRepository();
        final photos = _RetryPhotoRepository();
        final photo = XFile.fromData(
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aX1sAAAAASUVORK5CYII=',
          ),
        );
        final container = ProviderContainer(
          overrides: [
            currentUserProvider.overrideWithValue(
              const AuthUser(
                id: 'test-user-1',
                fullName: 'Student',
                email: 'test@aau.edu.et',
              ),
            ),
            ...reportDraftTestOverrides,
            itemRepositoryProvider.overrideWithValue(repository),
            imagePickerServiceProvider.overrideWithValue(_PhotoPicker(photo)),
            reportPhotoRepositoryProvider.overrideWithValue(photos),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(createTestApp(container: container));
        await fillLostReport(tester);
        await container
            .read(reportItemProvider.notifier)
            .pickImage(ReportImageSource.gallery);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Submit Report'));
        await tester.tap(find.text('Submit Report'));
        await tester.pumpAndSettle();

        expect((await repository.getAll()).length, 5);
        expect(container.read(reportItemProvider).selectedImage, photo);
        expect(container.read(reportItemProvider).title, 'Lost calculator');
        expect(container.read(reportItemProvider).isSubmitting, isFalse);
        expect(find.text('Photo upload failed. Please retry.'), findsOneWidget);

        photos.fail = false;
        await tester.ensureVisible(find.text('Submit Report'));
        await tester.tap(find.text('Submit Report'));
        await tester.pumpAndSettle();

        final saved = (await repository.getAll()).first;
        expect(saved.imageUrl, startsWith('item-photos/test-user-1/'));
        expect(
          await photos.download(saved.imageUrl!),
          await photo.readAsBytes(),
        );
        expect(photos.calls, 2);
        expect(container.read(reportItemProvider).selectedImage, isNull);
      },
    );

    testWidgets('prevents submission when no user is authenticated', (
      tester,
    ) async {
      final repository = InMemoryItemRepository();

      final container = ProviderContainer(
        overrides: [
          reportDraftLocalDataSourceProvider.overrideWith(
            (ref) => FakeReportDraftStorage(),
          ),
          reportDraftImageStorageProvider.overrideWith(
            (ref) => FakeReportDraftImageStorage(),
          ),
          currentUserProvider.overrideWithValue(null),
          itemRepositoryProvider.overrideWith((ref) => repository),
        ],
      );

      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(container: container));

      await container.read(itemsProvider.future);

      await fillLostReport(tester);

      await tester.ensureVisible(find.text('Submit Report'));
      await tester.tap(find.text('Submit Report'));
      await tester.pumpAndSettle();

      expect(
        find.text('Please sign in before submitting a report.'),
        findsOneWidget,
      );

      final savedItems = await repository.getAll();

      expect(savedItems.length, 5);
      expect(savedItems.any((item) => item.title == 'Lost calculator'), false);
    });
  });
}
