import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/feed/data/dto/item_dto.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/data/local/drift_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

ItemReport _found({String? matchedItemId}) => ItemReport(
  id: 'found-1',
  type: ReportType.found,
  title: 'Keys',
  description: 'A set of keys',
  category: ItemCategory.keys,
  location: '4 Kilo',
  reporterId: 'finder-1',
  createdAt: DateTime(2026, 1, 1),
  matchedItemId: matchedItemId,
);

Future<ItemReport> _roundTrip(ItemReport item) async {
  final document = FakeFirebaseFirestore().collection('items').doc(item.id);
  await document.set(ItemDto.fromDomain(item).toMap());
  return ItemDto.fromDoc(await document.get()).toDomain();
}

void main() {
  test('a linked report keeps matchedItemId in Firestore', () async {
    final item = _found(matchedItemId: 'lost-1');

    expect(await _roundTrip(item), item);
  });

  test('an unlinked report omits the field', () async {
    final item = _found();

    expect(
      ItemDto.fromDomain(item).toMap().containsKey('matchedItemId'),
      isFalse,
    );
    expect(await _roundTrip(item), item);
  });

  for (final version in [2, 3]) {
    test('upgrading from version $version keeps items and drafts', () async {
      final folder = await Directory.systemTemp.createTemp('match_migration');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/cache.sqlite');

      final old = AppDatabase.forFile(file);
      await DriftItemLocalDataSource(old).upsert(_found());
      await ReportDraftLocalDataSource(old, 'finder-1').save(
        reportType: 'found',
        title: 'Unsent wallet',
        description: 'Not submitted yet',
        location: '5 Kilo',
        handoverPoint: 'Security office',
      );
      await old.customStatement(
        'ALTER TABLE report_drafts DROP COLUMN matched_item_id',
      );
      if (version == 2) {
        await old.customStatement(
          'ALTER TABLE cached_items DROP COLUMN matched_item_id',
        );
      }
      await old.customStatement('PRAGMA user_version = $version');
      await old.close();

      final upgraded = AppDatabase.forFile(file);
      addTearDown(upgraded.close);
      final source = DriftItemLocalDataSource(upgraded);

      expect((await source.readAll()).single.matchedItemId, isNull);

      final draft = await ReportDraftLocalDataSource(
        upgraded,
        'finder-1',
      ).load();
      expect(draft?.title, 'Unsent wallet');
      expect(draft?.description, 'Not submitted yet');
      expect(draft?.handoverPoint, 'Security office');
      expect(draft?.matchedItemId, isNull);

      await source.upsert(_found(matchedItemId: 'lost-1'));
      expect((await source.readAll()).single.matchedItemId, 'lost-1');
    });
  }

  test('upgrading from version 3 keeps a cached link', () async {
    final folder = await Directory.systemTemp.createTemp('match_migration');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/cache.sqlite');

    final old = AppDatabase.forFile(file);
    await DriftItemLocalDataSource(old).upsert(_found(matchedItemId: 'lost-1'));
    await old.customStatement(
      'ALTER TABLE report_drafts DROP COLUMN matched_item_id',
    );
    await old.customStatement('PRAGMA user_version = 3');
    await old.close();

    final upgraded = AppDatabase.forFile(file);
    addTearDown(upgraded.close);
    final items = await DriftItemLocalDataSource(upgraded).readAll();

    expect(items.single.matchedItemId, 'lost-1');
  });
}
