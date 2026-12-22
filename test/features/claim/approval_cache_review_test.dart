import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_local_data_source.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/review_claims/presentation/providers/review_claims_providers.dart';

class _DropOfflineAfterApprovalItemRepo extends InMemoryItemRepository {
  bool failReads = false;

  @override
  Future<List<ItemReport>> getAll() {
    if (failReads) return Future.error(const NetworkException('Offline'));
    return super.getAll();
  }

  @override
  Future<ItemReport> updateStatus(String id, ItemStatus status) async {
    final updated = await super.updateStatus(id, status);
    failReads = true;
    return updated;
  }
}

const _custodian = AuthUser(
  id: 'custodian-1',
  fullName: 'Kebede Abebe',
  email: 'custodian@aau.edu.et',
  isCustodian: true,
);

void main() {
  test(
    'cached item becomes claimed when connection drops right after approval',
    () async {
      final remoteItems = _DropOfflineAfterApprovalItemRepo();
      final local = InMemoryItemLocalDataSource();
      final cachedItems = CachedItemRepository(remoteItems, local);
      final claims = InMemoryClaimRepository(itemRepository: remoteItems);

      final container = ProviderContainer.test(
        overrides: [
          currentUserProvider.overrideWithValue(_custodian),
          itemRepositoryProvider.overrideWithValue(cachedItems),
          claimRepositoryProvider.overrideWithValue(claims),
        ],
      );
      container.listen(itemsProvider, (_, _) {});
      container.listen(claimsProvider, (_, _) {});

      final initialItems = await container.read(itemsProvider.future);
      expect(
        initialItems.firstWhere((i) => i.id == 'item-2').status,
        ItemStatus.held,
      );

      final loadedClaims = await container.read(claimsProvider.future);
      final claim1 = loadedClaims.firstWhere((c) => c.id == 'claim-1');

      final ok = await container
          .read(reviewActionsProvider.notifier)
          .approve(claim1);

      expect(ok, isTrue);

      final itemsAfterOfflineRefresh = await container.read(
        itemsProvider.future,
      );
      expect(
        itemsAfterOfflineRefresh.firstWhere((i) => i.id == 'item-2').status,
        ItemStatus.claimed,
      );

      final cachedRows = await local.readAll();
      expect(
        cachedRows.firstWhere((i) => i.id == 'item-2').status,
        ItemStatus.claimed,
      );
    },
  );
}
