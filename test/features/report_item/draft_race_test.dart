import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/data/local/pending_submission_store.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

import '../../helpers/fake_draft_image_storage.dart';

class GatedStorage extends InMemoryReportDraftStorage {
  GatedStorage() : super({}, 'u1');

  Completer<void>? loadGate;
  Completer<void>? saveGate;
  bool failClear = false;

  @override
  Future<ReportDraftRow?> load() async {
    await loadGate?.future;
    return super.load();
  }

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
  }) async {
    await saveGate?.future;
    await super.save(
      reportType: reportType,
      title: title,
      description: description,
      category: category,
      location: location,
      handoverPoint: handoverPoint,
      imagePath: imagePath,
      matchedItemId: matchedItemId,
    );
  }

  @override
  Future<void> clear() async {
    if (failClear) throw Exception('clear failed');
    await super.clear();
  }
}

class GatedPicker implements ImagePickerService {
  final result = Completer<XFile?>();

  @override
  Future<XFile?> pickImage(ReportImageSource source) => result.future;
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late GatedStorage storage;
  late GatedPicker picker;
  late ProviderContainer container;

  setUp(() {
    storage = GatedStorage();
    picker = GatedPicker();
  });

  ReportItemNotifier start() {
    container = ProviderContainer.test(
      overrides: [
        reportDraftLocalDataSourceProvider.overrideWithValue(storage),
        reportDraftImageStorageProvider.overrideWithValue(
          FakeDraftImageStorage(),
        ),
        imagePickerServiceProvider.overrideWithValue(picker),
        pendingSubmissionStoreProvider.overrideWithValue(
          InMemoryPendingSubmissionStore(),
        ),
        itemRepositoryProvider.overrideWithValue(InMemoryItemRepository()),
        currentUserProvider.overrideWithValue(
          const AuthUser(id: 'u1', fullName: 'Test', email: 't@aau.edu.et'),
        ),
      ],
    );
    container.listen(reportItemProvider, (_, _) {});
    return container.read(reportItemProvider.notifier);
  }

  test('a slow restore keeps newly typed text', () async {
    await storage.save(
      reportType: 'lost',
      title: 'Old title',
      description: 'Old description',
      location: '4 Kilo',
      handoverPoint: '',
    );
    storage.loadGate = Completer<void>();
    final form = start();
    await settle();

    form.setTitle('New title');
    storage.loadGate!.complete();
    await settle();

    final state = container.read(reportItemProvider);
    expect(state.title, 'New title');
    expect(state.description, 'Old description');
  });

  test('discard during a save does not recreate the draft', () async {
    final form = start();
    await settle();
    storage.saveGate = Completer<void>();
    form.setTitle('Wallet');
    final saving = form.saveDraftNow();
    await settle();

    final discarding = form.discardDraft();
    storage.saveGate!.complete();
    await saving;
    await discarding;

    expect(storage.drafts, isEmpty);
  });

  test('a photo picked before discard is ignored', () async {
    final form = start();
    await settle();
    final picking = form.pickImage(ReportImageSource.gallery);

    await form.discardDraft();
    picker.result.complete(XFile('late.jpg'));
    await picking;

    expect(container.read(reportItemProvider).selectedImage, isNull);
    expect(storage.drafts, isEmpty);
  });

  test('failed cleanup after submit is reported', () async {
    final form = start();
    await settle();
    form.setTitle('Wallet');
    form.setDescription('Black wallet');
    form.setLocation('4 Kilo');
    form.setCategory(ItemCategory.keys);
    storage.failClear = true;

    final message = await form.submitReport();

    expect(message, contains('could not be removed'));
  });
}
