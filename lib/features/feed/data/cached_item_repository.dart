import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';

/// Keeps the local item cache synchronized with the remote repository.
///
/// If fetching all remote items fails due to a network error, cached
/// items are returned when available. Other errors are propagated.
class CachedItemRepository implements ItemRepository {
  CachedItemRepository(this.remote, this.local);

  final ItemRepository remote;
  final ItemLocalDataSource local;

  Future<void> _tryCache(Future<void> Function() write) async {
    try {
      await write();
    } catch (_) {
      // The remote call succeeded, so a cache failure must not fail it.
    }
  }

  @override
  Future<List<ItemReport>> getAll() async {
    try {
      final items = await remote.getAll();
      await _tryCache(() => local.replaceAll(items));
      return items;
    } on NetworkException {
      final cachedItems = await local.readAll();

      if (cachedItems.isEmpty) {
        rethrow;
      }

      return cachedItems;
    }
  }

  @override
  Future<ItemReport?> getById(String id) async {
    final item = await remote.getById(id);

    if (item != null) {
      await _tryCache(() => local.upsert(item));
    }

    return item;
  }

  @override
  Future<ItemReport> add(ItemReport item) async {
    final savedItem = await remote.add(item);
    await _tryCache(() => local.upsert(savedItem));
    return savedItem;
  }

  @override
  Future<ItemReport> updateStatus(String id, ItemStatus status) async {
    final updatedItem = await remote.updateStatus(id, status);
    await _tryCache(() => local.upsert(updatedItem));
    return updatedItem;
  }
}
