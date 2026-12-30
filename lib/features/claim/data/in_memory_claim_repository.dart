import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/claim/domain/claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';

class InMemoryClaimRepository implements ClaimRepository {
  InMemoryClaimRepository({this._itemRepository}) : _claims = [..._seed];

  final ItemRepository? _itemRepository;
  final List<ClaimRequest> _claims;
  int _nextId = 100;

  @override
  Future<List<ClaimRequest>> getAll() async => List.unmodifiable(_claims);

  @override
  Future<List<ClaimRequest>> getForItem(String itemId) async =>
      _claims.where((c) => c.itemId == itemId).toList();

  @override
  Future<List<ClaimRequest>> getForUser(String userId) async =>
      _claims.where((c) => c.claimantId == userId).toList();

  @override
  Future<ClaimRequest> add(ClaimRequest claim) async {
    final duplicate = _claims.any(
      (c) => c.itemId == claim.itemId && c.claimantId == claim.claimantId,
    );
    if (duplicate) {
      throw const ValidationException('You have already claimed this item.');
    }
    final saved = claim.copyWith(id: 'claim-${_nextId++}');
    _claims.insert(0, saved);
    return saved;
  }

  @override
  Future<ClaimRequest> updateStatus(String id, ClaimStatus status) async {
    final index = _claims.indexWhere((c) => c.id == id);
    if (index == -1) throw StateError('Claim $id not found');
    final updated = _claims[index].copyWith(status: status);
    _claims[index] = updated;
    return updated;
  }

  @override
  Future<ClaimRequest> approve(String claimId) async {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index == -1) throw StateError('Claim $claimId not found');

    final target = _claims[index];
    if (target.status != ClaimStatus.pending) {
      throw StateError('Claim $claimId is not pending');
    }

    if (_itemRepository != null) {
      final item = await _itemRepository.getById(target.itemId);
      if (item == null) throw StateError('Item ${target.itemId} not found');
      if (item.status != ItemStatus.held) {
        throw StateError('Item ${target.itemId} has not been received');
      }
      await _itemRepository.updateStatus(target.itemId, ItemStatus.claimed);
    }

    for (var i = 0; i < _claims.length; i++) {
      final current = _claims[i];
      if (current.itemId == target.itemId &&
          current.id != claimId &&
          current.status == ClaimStatus.pending) {
        _claims[i] = current.copyWith(status: ClaimStatus.rejected);
      }
    }

    final approved = target.copyWith(status: ClaimStatus.approved);
    _claims[index] = approved;
    return approved;
  }

  static final _seed = <ClaimRequest>[
    ClaimRequest(
      id: 'claim-1',
      itemId: 'item-2',
      claimantId: 'user-1',
      claimantName: 'Selam Kebede',
      message: 'The keyring has a small silver tag with my initials.',
      createdAt: DateTime(2026, 11, 22),
    ),
    ClaimRequest(
      id: 'claim-2',
      itemId: 'item-2',
      claimantId: 'user-3',
      claimantName: 'Dawit Alemu',
      message: 'I lost these near the library on Monday.',
      status: ClaimStatus.rejected,
      createdAt: DateTime(2026, 11, 23),
    ),
  ];
}
