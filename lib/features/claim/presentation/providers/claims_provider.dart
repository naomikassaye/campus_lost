import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/firestore_claim_repository.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';

final claimRepositoryProvider = Provider<ClaimRepository>((ref) {
  if (!ref.watch(firebaseEnabledProvider)) {
    return InMemoryClaimRepository(
      itemRepository: ref.watch(itemRepositoryProvider),
    );
  }
  return FirestoreClaimRepository(ref.watch(firestoreProvider));
});

class ClaimsNotifier extends AsyncNotifier<List<ClaimRequest>> {
  @override
  Future<List<ClaimRequest>> build() {
    final user = ref.watch(currentUserProvider);
    final repository = ref.watch(claimRepositoryProvider);

    if (user == null || !user.isEmailVerified) {
      return Future.value(const <ClaimRequest>[]);
    }
    return user.isCustodian
        ? repository.getAll()
        : repository.getForUser(user.id);
  }

  Future<void> add(ClaimRequest claim) async {
    await ref.read(claimRepositoryProvider).add(claim);
    await _refresh();
  }

  Future<void> updateStatus(String id, ClaimStatus status) async {
    await ref.read(claimRepositoryProvider).updateStatus(id, status);
    await _refresh();
  }

  Future<void> approve(String id) async {
    final approved = await ref.read(claimRepositoryProvider).approve(id);

    final repository = ref.read(itemRepositoryProvider);

    if (repository is CachedItemRepository) {
      await repository.recordConfirmedStatusMutation(
        approved.itemId,
        ItemStatus.claimed,
      );
    }

    await _refresh();
  }

  Future<void> _refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {}
  }
}

final claimsProvider =
    AsyncNotifierProvider<ClaimsNotifier, List<ClaimRequest>>(
      ClaimsNotifier.new,
      retry: (_, _) => null,
    );
