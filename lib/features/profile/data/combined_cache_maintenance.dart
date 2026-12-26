import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/profile/domain/cache_maintenance.dart';

class CombinedCacheMaintenance implements CacheMaintenance {
  CombinedCacheMaintenance(this.preferencesCache, this.itemCache);

  final CacheMaintenance preferencesCache;
  final ItemLocalDataSource itemCache;

  @override
  Future<void> save(String key, String value) =>
      preferencesCache.save(key, value);

  @override
  Future<String?> read(String key) => preferencesCache.read(key);

  @override
  Future<void> clear() async {
    await preferencesCache.clear();
    await itemCache.clear();
  }
}
