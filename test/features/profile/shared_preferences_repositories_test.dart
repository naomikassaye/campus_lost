import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/features/profile/data/shared_preferences_settings_repository.dart';
import 'package:campus_lost/features/profile/data/shared_preferences_cache_maintenance.dart';
import 'package:campus_lost/features/profile/domain/settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SharedPreferencesSettingsRepository', () {
    final repository = SharedPreferencesSettingsRepository();

    test('defaults to system theme when nothing is saved', () async {
      expect(await repository.loadThemeMode(), AppThemeMode.system);
    });

    test('saves and loads the selected theme', () async {
      await repository.saveThemeMode(AppThemeMode.dark);

      expect(await repository.loadThemeMode(), AppThemeMode.dark);
    });

    test('defaults to system theme for an unknown saved value', () async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('theme_mode', 'unknown');

      expect(await repository.loadThemeMode(), AppThemeMode.system);
    });

    test('supports all theme modes', () async {
      for (final mode in AppThemeMode.values) {
        await repository.saveThemeMode(mode);

        expect(await repository.loadThemeMode(), mode);
      }
    });
  });

  group('SharedPreferencesCacheMaintenance', () {
    final cache = SharedPreferencesCacheMaintenance();

    test('saves and reads a cached value', () async {
      await cache.save('items', 'cached items');

      expect(await cache.read('items'), 'cached items');
    });

    test('returns null when a value does not exist', () async {
      expect(await cache.read('missing'), isNull);
    });

    test('clears cached values', () async {
      await cache.save('items', 'cached items');
      await cache.save('drafts', 'cached drafts');

      await cache.clear();

      expect(await cache.read('items'), isNull);
      expect(await cache.read('drafts'), isNull);
    });

    test('clears cache without deleting the saved theme', () async {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setString('theme_mode', 'dark');
      await cache.save('items', 'cached items');

      await cache.clear();

      expect(preferences.getString('theme_mode'), 'dark');
      expect(await cache.read('items'), isNull);
    });
  });
}
