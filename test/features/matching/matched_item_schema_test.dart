import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/feed/data/dto/item_dto.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/data/local/drift_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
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

  test('upgrading a version 2 cache keeps items and adds the link', () async {
    final folder = await Directory.systemTemp.createTemp('match_migration');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/cache.sqlite');

    final old = AppDatabase.forFile(file);
    await DriftItemLocalDataSource(old).upsert(_found());
    await old.customStatement(
      'ALTER TABLE cached_items DROP COLUMN matched_item_id',
    );
        await old.customStatement(
      'ALTER TABLE report_drafts DROP COLUMN matched_item_id',
    );
    await old.customStatement('PRAGMA user_version = 2');
    await old.close();

    final upgraded = AppDatabase.forFile(file);
    addTearDown(upgraded.close);
    final source = DriftItemLocalDataSource(upgraded);

    expect((await source.readAll()).single.matchedItemId, isNull);

    await source.upsert(_found(matchedItemId: 'lost-1'));
    expect((await source.readAll()).single.matchedItemId, 'lost-1');
  });
}
