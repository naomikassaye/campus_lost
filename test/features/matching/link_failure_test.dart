import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/core/widgets/error_retry_view.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/my_activity/presentation/my_activity_screen.dart';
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

class _Items extends Fake implements ItemRepository {
  int loads = 0;

  @override
  Future<List<ItemReport>> getAll() async {
    loads++;
    if (loads == 1) throw Exception('offline');
    return [];
  }

  @override
  Future<ItemReport?> getById(String id) async => _lost;

  @override
  Future<ItemReport> add(ItemReport item) async =>
      throw Exception('save failed');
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

const _user = AuthUser(
  id: 'finder',
  fullName: 'Test Student',
  email: 'student@aau.edu.et',
);

void main() {
  test('a failed save keeps the form and the link', () async {
    final container = ProviderContainer(
      overrides: [
        ...draftTestOverrides,
        firebaseEnabledProvider.overrideWithValue(false),
        currentUserProvider.overrideWithValue(_user),
        imagePickerServiceProvider.overrideWithValue(_Picker()),
        reportPhotoRepositoryProvider.overrideWithValue(_Photos()),
        remoteItemRepositoryProvider.overrideWithValue(_Items()),
        pendingSubmissionStoreProvider.overrideWithValue(
          InMemoryPendingSubmissionStore(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(reportItemProvider, (_, _) {});

    final form = container.read(reportItemProvider.notifier);
    expect(await form.startFoundReport(_lost), isTrue);
    form.setDescription('Found near the library');
    form.setHandoverPoint('Security office');
    await form.pickImage(ReportImageSource.gallery);

    final message = await form.submitReport();

    expect(message, 'Unable to submit your report. Please try again.');
    final state = container.read(reportItemProvider);
    expect(state.matchedItemId, 'lost-1');
    expect(state.description, 'Found near the library');
    expect(state.isSubmitting, isFalse);
  });

  testWidgets('My Activity shows an error and Retry reloads', (tester) async {
    final items = _Items();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(_user),
          itemRepositoryProvider.overrideWith((ref) => items),
          claimRepositoryProvider.overrideWith(
            (ref) => InMemoryClaimRepository(),
          ),
        ],
        child: const MaterialApp(home: MyActivityScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorRetryView), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(ErrorRetryView),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorRetryView), findsNothing);
    expect(find.text('My reports'), findsOneWidget);
  });
}
