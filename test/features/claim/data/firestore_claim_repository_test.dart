import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/claim/data/firestore_claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';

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
