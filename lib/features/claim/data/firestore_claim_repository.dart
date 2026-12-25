import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/claim/data/dto/claim_dto.dart';
import 'package:campus_lost/features/claim/domain/claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';
import 'package:campus_lost/features/feed/data/dto/item_dto.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';

class FirestoreClaimRepository implements ClaimRepository {
  FirestoreClaimRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _claims =>
      _firestore.collection('claims');

  List<ClaimRequest> _newestFirst(QuerySnapshot<Map<String, dynamic>> snap) =>
      [for (final doc in snap.docs) ClaimDto.fromDoc(doc).toDomain()]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<List<ClaimRequest>> getAll() =>
      guardFirestore(() async => _newestFirst(await _claims.get()));

  @override
  Future<List<ClaimRequest>> getForItem(String itemId) => guardFirestore(
    () async =>
        _newestFirst(await _claims.where('itemId', isEqualTo: itemId).get()),
  );

  @override
  Future<List<ClaimRequest>> getForUser(String userId) => guardFirestore(
    () async => _newestFirst(
      await _claims.where('claimantId', isEqualTo: userId).get(),
    ),
  );

  @override
  Future<ClaimRequest> add(ClaimRequest claim) => guardFirestore(() async {
    final ref = await _claims.add(ClaimDto.fromDomain(claim).toMap());
    return claim.copyWith(id: ref.id);
  });

  @override
  Future<ClaimRequest> updateStatus(String id, ClaimStatus status) =>
      guardFirestore(() async {
        final ref = _claims.doc(id);
        final doc = await ref.get();
        if (!doc.exists) throw NotFoundException('Claim $id was not found.');
        final current = ClaimDto.fromDoc(doc).toDomain();

        await ref.update({'status': status.name});
        return current.copyWith(status: status);
      });

  @override
  Future<ClaimRequest> approve(String claimId) => guardFirestore(() async {
    final claimRef = _claims.doc(claimId);
    final claimDoc = await claimRef.get();
    if (!claimDoc.exists) {
      throw NotFoundException('Claim $claimId was not found.');
    }
    final claim = ClaimDto.fromDoc(claimDoc).toDomain();
    if (claim.status != ClaimStatus.pending) {
      throw const ValidationException('Only pending claims can be approved.');
    }

    final itemRef = _firestore.collection('items').doc(claim.itemId);
    final itemDoc = await itemRef.get();
    if (!itemDoc.exists) {
      throw NotFoundException('Item ${claim.itemId} was not found.');
    }
    final item = ItemDto.fromDoc(itemDoc).toDomain();
    if (!item.isClaimable) {
      throw const ValidationException(
        'This item is no longer available to claim.',
      );
    }

    final itemClaims = await _claims
        .where('itemId', isEqualTo: claim.itemId)
        .get();

    final batch = _firestore.batch();
    for (final doc in itemClaims.docs) {
      if (doc.id == claimId) continue;
      final other = ClaimDto.fromDoc(doc).toDomain();
      if (other.status == ClaimStatus.pending) {
        batch.update(doc.reference, {'status': ClaimStatus.rejected.name});
      }
    }
    batch.update(claimRef, {'status': ClaimStatus.approved.name});
    batch.update(itemRef, {'status': ItemStatus.claimed.name});
    await batch.commit();

    return claim.copyWith(status: ClaimStatus.approved);
  });
}
