import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/feed/data/in_memory_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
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
  late InMemoryItemLocalDataSource source;

  setUp(() => source = InMemoryItemLocalDataSource());

  test('readAll returns the newest item first', () async {
    await source.replaceAll([_item(1), _item(3), _item(2)]);

    final ids = (await source.readAll()).map((item) => item.id);

    expect(ids, ['item-3', 'item-2', 'item-1']);
  });

  test('replaceAll keeps only the latest $maxCachedItems', () async {
    await source.replaceAll([for (var i = 1; i <= 60; i++) _item(i)]);

    final items = await source.readAll();

    expect(items, hasLength(maxCachedItems));
    expect(items.first.id, 'item-60');
    expect(items.last.id, 'item-11');
  });

  test('replaceAll removes previously cached items', () async {
    await source.replaceAll([_item(1), _item(2)]);
    await source.replaceAll([_item(3)]);

    final items = await source.readAll();

    expect(items, hasLength(1));
    expect(items.single.id, 'item-3');
  });

  test('upsert inserts a new id and replaces an existing one', () async {
    await source.upsert(_item(1));
    await source.upsert(_item(1).copyWith(title: 'Changed'));

    final items = await source.readAll();

    expect(items, hasLength(1));
    expect(items.single.title, 'Changed');
  });

  test('upsert keeps only the latest $maxCachedItems', () async {
    for (var i = 1; i <= 60; i++) {
      await source.upsert(_item(i));
    }

    final items = await source.readAll();

    expect(items, hasLength(maxCachedItems));
    expect(items.first.id, 'item-60');
    expect(items.last.id, 'item-11');
  });

  test('clear empties the cache', () async {
    await source.upsert(_item(1));
    await source.clear();

    expect(await source.readAll(), isEmpty);
  });
}
