import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/domain/claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';

class _RecordingRepository implements ClaimRepository {
  final calls = <String>[];
  bool failReads = false;

  @override
  Future<List<ClaimRequest>> getAll() async {
    calls.add('getAll');
    if (failReads) throw Exception('refresh failed');
    return [];
  }

  @override
  Future<List<ClaimRequest>> getForUser(String userId) async {
    calls.add('getForUser:$userId');
    if (failReads) throw Exception('refresh failed');
    return [];
  }

  @override
  Future<List<ClaimRequest>> getForItem(String itemId) async => [];

  @override
  Future<ClaimRequest> add(ClaimRequest claim) async => claim;

  @override
  Future<ClaimRequest> updateStatus(String id, ClaimStatus status) async =>
      throw UnimplementedError();

  @override
  Future<ClaimRequest> approve(String claimId) async {
    calls.add('approve:$claimId');
    return ClaimRequest(
      id: claimId,
      itemId: 'item-1',
      claimantId: 'user-1',
      claimantName: 'S',
      message: 'm',
      status: ClaimStatus.approved,
      createdAt: DateTime(2026, 12, 1),
    );
  }
}

const _student = AuthUser(id: 'user-1', fullName: 'S', email: 's@aau.edu.et');
const _custodian = AuthUser(
  id: 'c-1',
  fullName: 'C',
  email: 'c@aau.edu.et',
  isCustodian: true,
);

Future<List<String>> _load(AuthUser? user) async {
  final repo = _RecordingRepository();
  final container = ProviderContainer.test(
    overrides: [
      currentUserProvider.overrideWithValue(user),
      claimRepositoryProvider.overrideWithValue(repo),
    ],
  );
  await container.read(claimsProvider.future);
  return repo.calls;
}

void main() {
  test('a student loads only their own claims', () async {
    expect(await _load(_student), ['getForUser:user-1']);
  });

  test('a custodian loads all claims', () async {
    expect(await _load(_custodian), ['getAll']);
  });

  test('a signed-out user triggers no read', () async {
    expect(await _load(null), isEmpty);
  });

  test('without Firebase the in-memory repositories are the default', () {
    final container = ProviderContainer.test();
    expect(
      container.read(itemRepositoryProvider),
      isA<InMemoryItemRepository>(),
    );
  });

  test('a failed refresh does not fail a successful claim write', () async {
    final repo = _RecordingRepository();
    final container = ProviderContainer.test(
      overrides: [
        currentUserProvider.overrideWithValue(_student),
        claimRepositoryProvider.overrideWithValue(repo),
      ],
    );
    container.listen(claimsProvider, (_, _) {});
    await container.read(claimsProvider.future);
    repo.failReads = true;

    await container.read(claimsProvider.notifier).approve('claim-1');

    expect(repo.calls, contains('approve:claim-1'));
    expect(container.read(claimsProvider).hasError, isTrue);
  });
}
