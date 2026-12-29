import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/claim/data/firestore_claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

ClaimRequest _claim({
  String itemId = 'item-1',
  String claimantId = 'user-1',
  DateTime? at,
}) => ClaimRequest(
  id: '',
  itemId: itemId,
  claimantId: claimantId,
  claimantName: 'Selam Kebede',
  message: 'It has my initials.',
  createdAt: at ?? DateTime(2026, 12, 1),
);

FirestoreClaimRepository _failingRepo(String code) {
  final firestore = _MockFirestore();
  when(() => firestore.collection('claims'))
      .thenThrow(FirebaseException(plugin: 'cloud_firestore', code: code));
  return FirestoreClaimRepository(firestore);
}

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreClaimRepository repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = FirestoreClaimRepository(firestore);
  });

  test('add stores a pending claim without an id and it reads back', () async {
    final saved = await repo.add(_claim());

    final data = (await firestore.collection('claims').doc(saved.id).get())
        .data()!;
    expect(data.containsKey('id'), isFalse);
    expect(data['status'], 'pending');
    expect(await repo.getForItem('item-1'), [saved]);
  });

  test('the document ID is made from the item and claimant', () async {
    final saved = await repo.add(_claim());

    expect(saved.id, 'item-1_user-1');
  });

  test('a second claim for the same item is refused', () async {
    await repo.add(_claim());

    await expectLater(repo.add(_claim()), throwsA(isA<ValidationException>()));
    expect(await repo.getAll(), hasLength(1));
  });

  test('an older claim with a random ID still counts', () async {
    await firestore.collection('claims').doc('legacy').set({
      'itemId': 'item-1',
      'claimantId': 'user-1',
    });

    await expectLater(repo.add(_claim()), throwsA(isA<ValidationException>()));
  });

  test('getAll is newest first; getForUser and getForItem filter', () async {
    await repo.add(_claim(itemId: 'old', at: DateTime(2026, 11, 1)));
    await repo.add(
      _claim(itemId: 'new', claimantId: 'user-2', at: DateTime(2026, 12, 1)),
    );

    expect((await repo.getAll()).map((c) => c.itemId), ['new', 'old']);
    expect((await repo.getForUser('user-2')).single.itemId, 'new');
    expect((await repo.getForItem('old')).single.claimantId, 'user-1');
  });

  group('updateStatus', () {
    test('changes the status', () async {
      final saved = await repo.add(_claim());

      final updated = await repo.updateStatus(saved.id, ClaimStatus.approved);

      expect(updated.status, ClaimStatus.approved);
      final stored = await firestore.collection('claims').doc(saved.id).get();
      expect(stored.data()!['status'], 'approved');
    });

    test('throws NotFoundException for a missing claim', () async {
      await expectLater(
        repo.updateStatus('missing', ClaimStatus.approved),
        throwsA(isA<NotFoundException>()),
      );
    });

    test(
      'throws ParseException and does not write for a bad document',
      () async {
        await firestore.collection('claims').doc('bad').set({
          'itemId': 'item-1',
          'claimantId': 'user-1',
          'claimantName': 'Selam',
          'message': 'x',
          'status': 'invalid-status',
          'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
        });

        await expectLater(
          repo.updateStatus('bad', ClaimStatus.approved),
          throwsA(isA<ParseException>()),
        );

        final stored = await firestore.collection('claims').doc('bad').get();
        expect(stored.data()!['status'], 'invalid-status');
      },
    );
  });

  group('approve', () {
    Future<void> seedItem(String id, {String status = 'held'}) =>
        firestore.collection('items').doc(id).set({
          'type': 'found',
          'title': 'Keys',
          'description': 'Blue keyring',
          'category': 'keys',
          'location': '5 Kilo',
          'handoverPoint': 'Guard desk',
          'imageUrl': null,
          'reporterId': 'custodian-1',
          'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
          'status': status,
        });

    test(
      'approves target, rejects pending siblings, and marks item claimed',
      () async {
        await seedItem('item-1');
        final target = await repo.add(_claim(claimantId: 'user-1'));
        final sibling = await repo.add(_claim(claimantId: 'user-2'));
        final otherItem = await repo.add(_claim(itemId: 'item-2'));

        final approved = await repo.approve(target.id);

        expect(approved.status, ClaimStatus.approved);
        expect(
          (await firestore.collection('claims').doc(target.id).get())
              .data()!['status'],
          'approved',
        );
        expect(
          (await firestore.collection('claims').doc(sibling.id).get())
              .data()!['status'],
          'rejected',
        );
        expect(
          (await firestore.collection('claims').doc(otherItem.id).get())
              .data()!['status'],
          'pending',
        );
        expect(
          (await firestore.collection('items').doc('item-1').get())
              .data()!['status'],
          ItemStatus.claimed.name,
        );
        expect(
          (await firestore.collection('approvals').doc('item-1').get())
              .data()!['claimId'],
          target.id,
        );
      },
    );

    test('is refused before the item is received', () async {
      await seedItem('item-1', status: 'open');
      final target = await repo.add(_claim());

      await expectLater(
        repo.approve(target.id),
        throwsA(isA<ValidationException>()),
      );

      expect((await repo.getAll()).single.status, ClaimStatus.pending);
    });

    test(
      'throws and leaves claims untouched when item is not claimable',
      () async {
        await seedItem('item-1', status: 'claimed');
        final target = await repo.add(_claim(claimantId: 'user-1'));
        final sibling = await repo.add(_claim(claimantId: 'user-2'));

        await expectLater(
          repo.approve(target.id),
          throwsA(isA<ValidationException>()),
        );

        expect(
          (await firestore.collection('claims').doc(target.id).get())
              .data()!['status'],
          'pending',
        );
        expect(
          (await firestore.collection('claims').doc(sibling.id).get())
              .data()!['status'],
          'pending',
        );
      },
    );
  });

  test('Firestore errors become AppExceptions', () async {
    await expectLater(
      _failingRepo('permission-denied').getAll(),
      throwsA(isA<PermissionException>()),
    );
    await expectLater(
      _failingRepo('unavailable').getForUser('u'),
      throwsA(isA<NetworkException>()),
    );
  });
}
