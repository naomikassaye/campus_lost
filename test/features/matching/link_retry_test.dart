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

class _Picker implements ImagePickerService {
  @override
  Future<XFile?> pickImage(ReportImageSource source) async =>
      XFile('found.jpg');
}

class _Photos extends Fake implements ReportPhotoRepository {
  @override
  Future<String> upload(String userId, XFile image) async => 'photos/x.jpg';
}

/// Saves the report, then loses the reply the first time.
class _Items extends Fake implements ItemRepository {
  ItemReport lost = _lost;
  final saved = <String, ItemReport>{};
  final attempts = <String>[];

  @override
  Future<List<ItemReport>> getAll() async => saved.values.toList();

  @override
  Future<ItemReport?> getById(String id) async =>
      id == lost.id ? lost : saved[id];

  @override
  Future<ItemReport> add(ItemReport item) async {
    attempts.add(item.id);
    final existing = saved[item.id];
    if (existing != null) return existing;
    saved[item.id] = item;
    if (attempts.length == 1) throw Exception('reply lost');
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
  late ProviderContainer container;

  setUp(() {
    items = _Items();
    container = ProviderContainer(
      overrides: [
        ...draftTestOverrides,
        firebaseEnabledProvider.overrideWithValue(false),
        currentUserProvider.overrideWithValue(
          const AuthUser(
            id: 'finder',
            fullName: 'Test Student',
            email: 'student@aau.edu.et',
          ),
        ),
        imagePickerServiceProvider.overrideWithValue(_Picker()),
        reportPhotoRepositoryProvider.overrideWithValue(_Photos()),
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

  Future<ReportItemNotifier> fillAndFail() async {
    final form = container.read(reportItemProvider.notifier);
    expect(await form.startFoundReport(_lost), isTrue);
    form.setDescription('Found near the library');
    form.setHandoverPoint('Security office');
    await form.pickImage(ReportImageSource.gallery);
    expect(await form.submitReport(), startsWith('Unable to submit'));
    return form;
  }

  test('retry reuses the same report even if the lost item closed', () async {
    final form = await fillAndFail();
    items.lost = _lost.copyWith(
      status: ItemStatus.values.firstWhere((s) => s != ItemStatus.open),
    );

    expect(await form.submitReport(), contains('submitted successfully'));
    expect(items.attempts.toSet(), hasLength(1));
    expect(items.saved.values.single.matchedItemId, 'lost-1');
  });

  test('removing the link makes it a different report', () async {
    final form = await fillAndFail();
    form.removeLink();

    expect(await form.submitReport(), contains('submitted successfully'));
    expect(items.attempts.toSet(), hasLength(2));
  });

  test('an edited report cannot keep a link to a closed item', () async {
    final form = await fillAndFail();
    items.lost = _lost.copyWith(
      status: ItemStatus.values.firstWhere((s) => s != ItemStatus.open),
    );
    form.setDescription('Edited after the failed try');

    expect(
      await form.submitReport(),
      startsWith('This lost item can no longer be linked.'),
    );
    expect(items.attempts, hasLength(1));
  });
}
