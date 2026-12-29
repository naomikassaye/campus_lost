import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/data/local/pending_submission_store.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_photo_provider.dart';

import '../../helpers/report_draft_fakes.dart';

class _User extends Fake implements AuthUser {
  @override
  String get id => 'finder';
}

class _Picker implements ImagePickerService {
  @override
  Future<XFile?> pickImage(ReportImageSource source) async =>
      XFile('found.jpg');
}

class _Photos extends Fake implements ReportPhotoRepository {
  int uploads = 0;

  @override
  Future<String> upload(String userId, XFile image) async {
    uploads++;
    return 'photos/found.jpg';
  }
}

class _Items extends Fake implements ItemRepository {
  ItemReport? lost;
  bool offline = false;
  final added = <ItemReport>[];

  @override
  Future<List<ItemReport>> getAll() async => added;

  @override
  Future<ItemReport?> getById(String id) async {
    if (offline) throw Exception('offline');
    return lost;
  }

  @override
  Future<ItemReport> add(ItemReport item) async {
    added.add(item);
    return item;
  }
}

final _lost = ItemReport(
  id: 'lost-1',
  type: ReportType.lost,
  title: 'Keys',
  description: 'A set of keys',
  category: ItemCategory.keys,
  location: '4 Kilo',
  reporterId: 'owner',
  createdAt: DateTime(2026),
);

void main() {
  late _Items items;
  late _Photos photos;
  late ProviderContainer container;

  setUp(() {
    items = _Items()..lost = _lost;
    photos = _Photos();
    container = ProviderContainer(
      overrides: [
        ...draftTestOverrides,
        firebaseEnabledProvider.overrideWithValue(false),
        currentUserProvider.overrideWithValue(_User()),
        imagePickerServiceProvider.overrideWithValue(_Picker()),
        reportPhotoRepositoryProvider.overrideWithValue(photos),
        remoteItemRepositoryProvider.overrideWithValue(items),
        pendingSubmissionStoreProvider.overrideWithValue(
          InMemoryPendingSubmissionStore(),
        ),
      ],
    );
    container.listen(reportItemProvider, (_, _) {});
    container.listen(itemsProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  Future<String?> submitLinkedReport() async {
    final form = container.read(reportItemProvider.notifier);

    expect(await form.startFoundReport(_lost), isTrue);
    form.setDescription('Found near the library');
    form.setHandoverPoint('Security office');
    await form.pickImage(ReportImageSource.gallery);

    return form.submitReport();
  }

  test('saves the link to an open lost item', () async {
    final message = await submitLinkedReport();

    expect(message, contains('submitted successfully'));
    expect(items.added.single.matchedItemId, 'lost-1');
    expect(items.added.single.type, ReportType.found);
  });

  final badTargets = <String, ItemReport?>{
    'is missing': null,
    'is not a lost report': _lost.copyWith(type: ReportType.found),
    'is no longer open': _lost.copyWith(
      status: ItemStatus.values.firstWhere((s) => s != ItemStatus.open),
    ),
    'belongs to the finder': _lost.copyWith(reporterId: 'finder'),
  };

  for (final entry in badTargets.entries) {
    test('rejects a link when the target ${entry.key}', () async {
      items.lost = entry.value;

      final message = await submitLinkedReport();

      expect(message, startsWith('This lost item can no longer be linked.'));
      expect(items.added, isEmpty);
      expect(photos.uploads, 0);
      expect(container.read(reportItemProvider).matchedItemId, 'lost-1');
    });
  }

  test('keeps the draft when the target cannot be checked', () async {
    items.offline = true;

    final message = await submitLinkedReport();

    expect(message, 'Unable to submit your report. Please try again.');
    expect(items.added, isEmpty);
    expect(photos.uploads, 0);
    expect(container.read(reportItemProvider).matchedItemId, 'lost-1');
  });
}
