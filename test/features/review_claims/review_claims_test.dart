import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/review_claims/domain/claim_rules.dart';
import 'package:campus_lost/features/review_claims/presentation/providers/review_claims_providers.dart';
import 'package:campus_lost/features/review_claims/presentation/review_claims_screen.dart';

ItemReport _item(ItemStatus status) => ItemReport(
  id: 'item-x',
  type: ReportType.found,
  title: 'Keys',
  description: 'Three keys on a ring.',
  category: ItemCategory.keys,
  location: '5 Kilo',
  reporterId: 'custodian-1',
  createdAt: DateTime(2026, 11, 25),
  status: status,
);

ClaimRequest _claim(ClaimStatus status) => ClaimRequest(
  id: 'claim-x',
  itemId: 'item-x',
  claimantId: 'user-1',
  claimantName: 'Selam Kebede',
  message: 'Silver tag with my initials.',
  status: status,
  createdAt: DateTime(2026, 11, 25),
);

class _FailingClaimRepository implements ClaimRepository {
  @override
  Future<List<ClaimRequest>> getAll() async => [];

  @override
  Future<List<ClaimRequest>> getForItem(String itemId) async => [];

  @override
  Future<List<ClaimRequest>> getForUser(String userId) async => [];

  @override
  Future<ClaimRequest> add(ClaimRequest claim) async =>
      throw StateError('boom');

  @override
  Future<ClaimRequest> updateStatus(String id, ClaimStatus status) async =>
      throw StateError('boom');

  @override
  Future<ClaimRequest> approve(String claimId) async =>
      throw StateError('boom');
}

const _student = AuthUser(
  id: 'user-1',
  fullName: 'Selam Kebede',
  email: 'student@aau.edu.et',
);

const _custodian = AuthUser(
  id: 'custodian-1',
  fullName: 'Kebede Abebe',
  email: 'custodian@aau.edu.et',
  isCustodian: true,
);

void main() {
  test('ClaimRules canApprove works', () {
    expect(ClaimRules.canApprove(_item(ItemStatus.open)), isFalse);
    expect(ClaimRules.canApprove(_item(ItemStatus.held)), isTrue);
    expect(ClaimRules.canApprove(_item(ItemStatus.claimed)), isFalse);
  });

  test('ReviewActionsNotifier handles failure safely', () async {
    final container = ProviderContainer.test(
      overrides: [
        claimRepositoryProvider.overrideWithValue(_FailingClaimRepository()),
      ],
    );

    final ok = await container
        .read(reviewActionsProvider.notifier)
        .approve(_claim(ClaimStatus.pending));

    expect(ok, isFalse);
    expect(container.read(reviewActionsProvider), isFalse);
  });

  testWidgets('ReviewClaimsScreen restricts students and handles workflow', (
    tester,
  ) async {
    // Student view.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(_student),
          claimRepositoryProvider.overrideWith(
            (ref) => InMemoryClaimRepository(),
          ),
          itemRepositoryProvider.overrideWith(
            (ref) => InMemoryItemRepository(),
          ),
        ],
        child: const MaterialApp(home: ReviewClaimsScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Only custodians can review claims.'), findsOneWidget);

    // Dispose of the student ProviderScope before creating a new one.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    // Custodian workflow with predictable repositories.
    final itemRepository = InMemoryItemRepository();
    final claimRepository = InMemoryClaimRepository(
      itemRepository: itemRepository,
    );
    final diagnosticContainer = ProviderContainer.test(
      overrides: [
        currentUserProvider.overrideWithValue(_custodian),
        firebaseEnabledProvider.overrideWithValue(false),
        itemRepositoryProvider.overrideWithValue(itemRepository),
      ],
    );

    final loadedItems = await diagnosticContainer.read(itemsProvider.future);

    expect(loadedItems.any((item) => item.id == 'item-2'), isTrue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(_custodian),
          firebaseEnabledProvider.overrideWithValue(false),
          claimRepositoryProvider.overrideWithValue(claimRepository),
          itemRepositoryProvider.overrideWithValue(itemRepository),
        ],
        retry: (retryCount, error) => null,
        child: const MaterialApp(home: ReviewClaimsScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Pending'), findsWidgets);
    expect(find.text('Set of keys'), findsOneWidget);

    // Approve claim-1 for item-2.
    await tester.tap(find.byKey(const Key('approve-claim-1')));
    await tester.pumpAndSettle();
    expect(find.text('Claim approved.'), findsOneWidget);

    // Verify that the repository updated the item.
    expect(
      (await itemRepository.getById('item-2'))?.status,
      ItemStatus.claimed,
    );

    // Switch to the Approved filter.
    final approvedFilter = find.descendant(
      of: find.byType(SegmentedButton<ClaimStatus>),
      matching: find.text('Approved'),
    );

    expect(approvedFilter, findsOneWidget);

    await tester.tap(approvedFilter);
    await tester.pumpAndSettle();

    // Verify that the approved claim and updated item are displayed.
    expect(find.text('Set of keys'), findsOneWidget);
    expect(find.text('Item status: claimed'), findsOneWidget);
    // Mark the approved claim as returned.
    await tester.tap(find.byKey(const Key('return-claim-1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('return-claim-1')), findsNothing);
  });
}
