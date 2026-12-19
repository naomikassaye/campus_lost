import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/data/local/drift_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

ItemReport _item(int number) => ItemReport(
  id: 'item-$number',
  type: ReportType.found,
  title: 'Item $number',
  description: 'Description $number',
  category: ItemCategory.keys,
  location: '4 Kilo',
  reporterId: 'user-1',
  createdAt: DateTime(2026, 1, 1).add(Duration(days: number)),
);

void main() {
  late AppDatabase database;
  late DriftItemLocalDataSource source;

  setUp(() {
    database = AppDatabase.forTesting();
    source = DriftItemLocalDataSource(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('readAll returns newest item first', () async {
    await source.replaceAll([_item(1), _item(3), _item(2)]);

    final ids = (await source.readAll()).map((item) => item.id);

    expect(ids, ['item-3', 'item-2', 'item-1']);
  });

  test('replaceAll keeps only latest $maxCachedItems', () async {
    await source.replaceAll([for (var i = 1; i <= 60; i++) _item(i)]);

    final items = await source.readAll();

    expect(items, hasLength(maxCachedItems));
    expect(items.first.id, 'item-60');
    expect(items.last.id, 'item-11');
  });

  test('replaceAll removes old cached items', () async {
    await source.replaceAll([_item(1), _item(2)]);
    await source.replaceAll([_item(3)]);

    expect((await source.readAll()).map((item) => item.id), ['item-3']);
  });

  test('upsert inserts and replaces matching id', () async {
    await source.upsert(_item(1));
    await source.upsert(_item(1).copyWith(title: 'Changed'));

    final items = await source.readAll();

    expect(items, hasLength(1));
    expect(items.single.title, 'Changed');
  });

  test('upsert keeps latest $maxCachedItems', () async {
    for (var i = 1; i <= 60; i++) {
      await source.upsert(_item(i));
    }

    final items = await source.readAll();

    expect(items, hasLength(maxCachedItems));
    expect(items.first.id, 'item-60');
    expect(items.last.id, 'item-11');
  });

  test('concurrent upserts preserve all newest items', () async {
    await Future.wait([for (var i = 1; i <= 60; i++) source.upsert(_item(i))]);

    final items = await source.readAll();

    expect(items, hasLength(maxCachedItems));
    expect(items.first.id, 'item-60');
    expect(items.last.id, 'item-11');
    expect(items.map((item) => item.id).toSet(), hasLength(maxCachedItems));
  });

  test('clear empties cache', () async {
    await source.upsert(_item(1));
    await source.clear();

    expect(await source.readAll(), isEmpty);
  });

  test('stores nullable fields and item status correctly', () async {
    final item = _item(1).copyWith(
      handoverPoint: 'Library entrance',
      imageUrl: 'https://example.com/item.jpg',
      status: ItemStatus.held,
    );

    await source.upsert(item);

    final result = (await source.readAll()).single;

    expect(result.handoverPoint, 'Library entrance');
    expect(result.imageUrl, 'https://example.com/item.jpg');
    expect(result.status, ItemStatus.held);
  });

  test(
    'data persists after closing and reopening the same database file',
    () async {
      await database.close();

      final directory = await Directory.systemTemp.createTemp('campus_lost_');
      final file = File('${directory.path}/cache.sqlite');

      try {
        final originalItem = _item(7).copyWith(
          handoverPoint: 'Library entrance',
          imageUrl: 'https://example.com/item.jpg',
          status: ItemStatus.held,
        );

        final firstDatabase = AppDatabase.forFile(file);
        final firstSource = DriftItemLocalDataSource(firstDatabase);

        await firstSource.upsert(originalItem);
        await firstDatabase.close();

        final reopenedDatabase = AppDatabase.forFile(file);
        final reopenedSource = DriftItemLocalDataSource(reopenedDatabase);

        try {
          final items = await reopenedSource.readAll();

          expect(items, hasLength(1));
          expect(items.single.id, originalItem.id);
          expect(items.single.title, originalItem.title);
          expect(items.single.description, originalItem.description);
          expect(items.single.location, originalItem.location);
          expect(items.single.handoverPoint, originalItem.handoverPoint);
          expect(items.single.imageUrl, originalItem.imageUrl);
          expect(items.single.status, originalItem.status);
          expect(items.single.createdAt, originalItem.createdAt);
        } finally {
          await reopenedDatabase.close();
        }
      } finally {
        await directory.delete(recursive: true);
        database = AppDatabase.forTesting();
      }
    },
  );
}
