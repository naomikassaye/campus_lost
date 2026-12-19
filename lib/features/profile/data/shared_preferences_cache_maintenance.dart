import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/features/profile/domain/cache_maintenance.dart';

class SharedPreferencesCacheMaintenance implements CacheMaintenance {
  static const String _cachePrefix = 'campus_cache_';

  @override
  Future<void> save(String key, String value) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString('$_cachePrefix$key', value);
  }

  @override
  Future<String?> read(String key) async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getString('$_cachePrefix$key');
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();

    final cacheKeys = preferences
        .getKeys()
        .where((key) => key.startsWith(_cachePrefix))
        .toList();

    for (final key in cacheKeys) {
      await preferences.remove(key);
    }
  }
}
