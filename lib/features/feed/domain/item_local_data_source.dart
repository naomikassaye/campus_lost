import 'package:campus_lost/features/feed/domain/item_report.dart';

/// Maximum number of item reports retained in the offline cache.
const int maxCachedItems = 50;

/// Contract for locally cached item reports.
///
/// The cache retains at most [maxCachedItems] reports, ordered
/// by createdAt from newest to oldest.
abstract interface class ItemLocalDataSource {
  /// Returns cached items, ordered by createdAt from newest to oldest.
  Future<List<ItemReport>> readAll();

  /// Replaces the cache with [items], retaining only the newest
  /// [maxCachedItems] reports by createdAt.
  Future<void> replaceAll(List<ItemReport> items);

  /// Inserts the item or replaces the row with the same id,
  /// retaining only the newest [maxCachedItems] reports by createdAt.
  Future<void> upsert(ItemReport item);

  /// Removes all cached items.
  Future<void> clear();
}
