import 'package:campus_lost/features/feed/domain/item_report.dart';

/// How many items the offline cache keeps.
const int maxCachedItems = 50;

/// Contract for locally cached item reports.
abstract interface class ItemLocalDataSource {
  /// Returns cached items, newest first.
  Future<List<ItemReport>> readAll();

  /// Replaces the cache with [items], keeping only the latest
  /// [maxCachedItems].
  Future<void> replaceAll(List<ItemReport> items);

  /// Inserts the item or replaces the row with the same id,
  /// keeping only the latest [maxCachedItems].
  Future<void> upsert(ItemReport item);

  /// Removes all cached items.
  Future<void> clear();
}
