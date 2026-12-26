import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/feed/data/firestore_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

ItemReport _item({
  String title = 'Keys',
  DateTime? at,
  String? handoverPoint = 'Guard desk',
}) => ItemReport(
  id: '',
  type: ReportType.found,
  title: title,
  description: 'Three keys on a ring.',
  category: ItemCategory.keys,
  location: '5 Kilo',
  handoverPoint: handoverPoint,
  reporterId: 'user-1',
  createdAt: at ?? DateTime(2026, 12, 1),
);

FirestoreItemRepository _failingRepo(String code) {
  final firestore = _MockFirestore();
  when(() => firestore.collection('items'))
      .thenThrow(FirebaseException(plugin: 'cloud_firestore', code: code));
  return FirestoreItemRepository(firestore);
}

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreItemRepository repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = FirestoreItemRepository(firestore);
  });

  test(
    'add then getById round-trips, with and without optional fields',
    () async {
      final full = await repo.add(_item());
      final bare = await repo.add(_item(handoverPoint: null));

      expect(await repo.getById(full.id), full);
      expect(await repo.getById(bare.id), bare);

      final data = (await firestore.collection('items').doc(full.id).get())
          .data()!;
      expect(data.containsKey('id'), isFalse);
    },
  );

  test(
    'retry with the same submission ID does not duplicate a report',
    () async {
      final item = _item().copyWith(
        id: 'report-123',
        imageUrl: 'item-photos/user-1/0123456789abcdef0123456789abcdef',
      );
      expect(await repo.add(item), item);
      expect(await repo.add(item), item);
      expect(await repo.getAll(), [item]);
      await expectLater(
        repo.add(item.copyWith(title: 'Different item')),
        throwsA(isA<ValidationException>()),
      );
    },
  );

  test('getAll returns the newest item first', () async {
    await repo.add(_item(title: 'Old', at: DateTime(2026, 11, 1)));
    await repo.add(_item(title: 'New', at: DateTime(2026, 12, 1)));

    expect((await repo.getAll()).map((i) => i.title), ['New', 'Old']);
  });

  test('getById returns null for a missing item', () async {
    expect(await repo.getById('missing'), isNull);
  });

  group('updateStatus', () {
    test('changes the status', () async {
      final saved = await repo.add(_item());

      final updated = await repo.updateStatus(saved.id, ItemStatus.claimed);

      expect(updated.status, ItemStatus.claimed);
      expect((await repo.getById(saved.id))!.status, ItemStatus.claimed);
    });

    test('throws NotFoundException for a missing item', () async {
      await expectLater(
        repo.updateStatus('missing', ItemStatus.claimed),
        throwsA(isA<NotFoundException>()),
      );
    });

    test(
      'throws ParseException and does not write for a bad document',
      () async {
        await firestore.collection('items').doc('bad').set({
          'type': 'found',
          'title': 'x',
          'description': 'x',
          'category': 'invalid-category',
          'location': 'x',
          'reporterId': 'u',
          'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
          'status': 'open',
        });

        await expectLater(
          repo.updateStatus('bad', ItemStatus.claimed),
          throwsA(isA<ParseException>()),
        );

        final stored = await firestore.collection('items').doc('bad').get();
        expect(stored.data()!['status'], 'open');
      },
    );
  });

  test('Firestore errors become AppExceptions', () async {
    await expectLater(
      _failingRepo('permission-denied').getAll(),
      throwsA(isA<PermissionException>()),
    );
    await expectLater(
      _failingRepo('unavailable').getById('x'),
      throwsA(isA<NetworkException>()),
    );
  });
}
