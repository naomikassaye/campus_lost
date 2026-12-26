import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/profile/domain/cache_maintenance.dart';

class CombinedCacheMaintenance implements CacheMaintenance {
  CombinedCacheMaintenance(
    this.preferencesCache,
    this.itemCache, {
    this.itemRepository,
  });

  final CacheMaintenance preferencesCache;
  final ItemLocalDataSource itemCache;
  final CachedItemRepository? itemRepository;

  @override
  Future<void> save(String key, String value) =>
      preferencesCache.save(key, value);

  @override
  Future<String?> read(String key) => preferencesCache.read(key);

  @override
  Future<void> clear() {
    final repository = itemRepository;
    if (repository == null) return _clearAll();
    return repository.clearCache(_clearAll);
  }

  Future<void> _clearAll() async {
    try {
      await preferencesCache.clear();
    } finally {
      // Clear items even if clearing preferences failed.
      await itemCache.clear();
    }
  }
}
