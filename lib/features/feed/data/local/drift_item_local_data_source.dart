import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:drift/drift.dart';

class DriftItemLocalDataSource implements ItemLocalDataSource {
  DriftItemLocalDataSource(this.database);

  final AppDatabase database;

  List<ItemReport> _newestFirst(Iterable<ItemReport> items) {
    final sorted = items.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<List<ItemReport>> readAll() async {
    final rows = await database.select(database.cachedItems).get();

    return _newestFirst(rows.map(_toDomain));
  }

  @override
  Future<void> replaceAll(List<ItemReport> items) async {
    await database.transaction(() async {
      await database.delete(database.cachedItems).go();

      final latest = _newestFirst(items).take(maxCachedItems);

      for (final item in latest) {
        await database
            .into(database.cachedItems)
            .insertOnConflictUpdate(_toRow(item));
      }
    });
  }

  @override
  Future<void> upsert(ItemReport item) async {
    await database.transaction(() async {
      // Insert or update the item.
      await database
          .into(database.cachedItems)
          .insertOnConflictUpdate(_toRow(item));

      // Read the updated cache inside the same transaction.
      final rows = await database.select(database.cachedItems).get();

      // Keep only the newest 50 items.
      final latest = _newestFirst(rows.map(_toDomain)).take(maxCachedItems);

      // Replace the cache with the trimmed result.
      await database.delete(database.cachedItems).go();

      for (final cached in latest) {
        await database
            .into(database.cachedItems)
            .insertOnConflictUpdate(_toRow(cached));
      }
    });
  }

  @override
  Future<void> clear() async {
    await database.delete(database.cachedItems).go();
  }

  ItemReport _toDomain(CachedItemRow row) {
    return ItemReport(
      id: row.id,
      type: ReportType.values.byName(row.type),
      title: row.title,
      description: row.description,
      category: ItemCategory.values.byName(row.category),
      location: row.location,
      handoverPoint: row.handoverPoint,
      imageUrl: row.imageUrl,
      reporterId: row.reporterId,
      createdAt: row.createdAt,
      status: ItemStatus.values.byName(row.status),
      matchedItemId: row.matchedItemId,
    );
  }

  CachedItemsCompanion _toRow(ItemReport item) {
    return CachedItemsCompanion.insert(
      id: item.id,
      type: item.type.name,
      title: item.title,
      description: item.description,
      category: item.category.name,
      location: item.location,
      handoverPoint: Value(item.handoverPoint),
      imageUrl: Value(item.imageUrl),
      reporterId: item.reporterId,
      createdAt: item.createdAt,
      status: item.status.name,
      matchedItemId: Value(item.matchedItemId),
    );
  }
}
