import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';

/// Keeps the local item cache synchronized with the remote repository.
///
/// If fetching all remote items fails due to a network error, cached
/// items are returned when available. Other errors are propagated.
///
/// Cache writes are best-effort: if local storage fails, successful remote
/// operations still return their remote results.
class CachedItemRepository implements ItemRepository {
  CachedItemRepository(this.remote, this.local);

  final ItemRepository remote;
  final ItemLocalDataSource local;

  /// Changes whenever a successful remote mutation occurs.
  ///
  /// A getAll request captures this value when it starts. If a mutation
  /// completes before that request returns, its old snapshot must not
  /// replace the newer cache contents.
  int _mutationVersion = 0;

  /// Changes when the cache is cleared, so that requests started earlier
  /// cannot save their results afterwards.
  int _cacheGeneration = 0;

  /// Above zero while cache writes are switched off, such as during sign-out.
  int _suspensions = 0;

  /// Runs [action] without saving any request result to the cache. Requests
  /// started while it runs cannot save their results afterwards either.
  Future<T> runWithoutCaching<T>(Future<T> Function() action) async {
    _suspensions++;
    try {
      return await action();
    } finally {
      _cacheGeneration++;
      _suspensions--;
    }
  }

  /// Serializes cache writes so an older replaceAll cannot finish after
  /// and overwrite a newer mutation's upsert.
  Future<void> _cacheWriteQueue = Future<void>.value();

  /// Runs [clear] after any cache write already in progress.
  Future<void> clearCache(Future<void> Function() clear) {
    _cacheGeneration++;

    final done = _cacheWriteQueue
        .then((_) => clear())
        // Also reject requests that started while clearing.
        .whenComplete(() => _cacheGeneration++);

    _cacheWriteQueue = done.catchError((Object _) {});
    return done;
  }

  Future<void> _tryCache(int generation, Future<void> Function() write) async {
    final nextWrite = _cacheWriteQueue.then((_) async {
      if (_suspensions > 0 || generation != _cacheGeneration) return;
      await write();
    });

    // Keep the queue usable even if a cache operation fails.
    _cacheWriteQueue = nextWrite.catchError((Object _) {});

    try {
      await nextWrite;
    } catch (_) {
      // Remote operation succeeded, so a cache failure must not fail it.
    }
  }

  Future<void> recordConfirmedStatusMutation(
    String id,
    ItemStatus status,
  ) async {
    _mutationVersion++;

    await _tryCache(_cacheGeneration, () async {
      final items = await local.readAll();
      final item = items.where((item) => item.id == id).firstOrNull;
      if (item != null) {
        await local.upsert(item.copyWith(status: status));
      }
    });
  }

  @override
  Future<List<ItemReport>> getAll() async {
    final fetchVersion = _mutationVersion;
    final generation = _cacheGeneration;

    try {
      final items = await remote.getAll();

      await _tryCache(generation, () async {
        // Check when the write reaches the queue, not just when the
        // remote response arrives. A mutation may have happened while
        // this cache write was waiting.
        if (fetchVersion != _mutationVersion) {
          return;
        }

        await local.replaceAll(items);
      });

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
    final fetchVersion = _mutationVersion;
    final generation = _cacheGeneration;
    final item = await remote.getById(id);

    if (item != null) {
      await _tryCache(generation, () async {
        // Ignore a response that became stale during the remote request.
        if (fetchVersion != _mutationVersion) {
          return;
        }

        await local.upsert(item);
      });
    }

    return item;
  }

  @override
  Future<ItemReport> add(ItemReport item) async {
    final generation = _cacheGeneration;
    final savedItem = await remote.add(item);

    // Invalidate any getAll snapshot that started before this mutation.
    _mutationVersion++;

    await _tryCache(generation, () => local.upsert(savedItem));
    return savedItem;
  }

  @override
  Future<ItemReport> updateStatus(String id, ItemStatus status) async {
    final generation = _cacheGeneration;
    final updatedItem = await remote.updateStatus(id, status);

    // Invalidate any getAll snapshot that started before this mutation.
    _mutationVersion++;

    await _tryCache(generation, () => local.upsert(updatedItem));
    return updatedItem;
  }
}
