import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/data/local/drift_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/profile/data/shared_preferences_settings_repository.dart';
import 'package:campus_lost/features/profile/domain/settings_repository.dart';
import 'package:campus_lost/features/profile/presentation/providers/profile_providers.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sign out clears cached data and keeps the theme', () async {
    SharedPreferences.setMockInitialValues({});

    final database = AppDatabase.forTesting();
    addTearDown(database.close);
    final items = DriftItemLocalDataSource(database);

    final container = ProviderContainer.test(
      overrides: [
        firebaseEnabledProvider.overrideWithValue(false),
        authRepositoryProvider.overrideWith((ref) => InMemoryAuthRepository()),
        itemLocalDataSourceProvider.overrideWithValue(items),
      ],
    );

    final controller = container.read(authControllerProvider.notifier);
    await controller.signIn(
      email: 'student@aau.edu.et',
      password: 'password123',
    );

    // Save one item, one cached value and a theme.
    await items.upsert(
      ItemReport(
        id: 'item-1',
        type: ReportType.values.first,
        title: 'Keys',
        description: 'A set of keys',
        category: ItemCategory.values.first,
        location: 'Library',
        reporterId: 'user-1',
        createdAt: DateTime(2026),
        status: ItemStatus.values.first,
      ),
    );
    final cache = container.read(cacheMaintenanceProvider);
    await cache.save('recent', 'keys');
    final settings = SharedPreferencesSettingsRepository();
    await settings.saveThemeMode(AppThemeMode.dark);

    expect(await items.readAll(), isNotEmpty);
    expect(await cache.read('recent'), 'keys');

    final cacheCleared = await controller.signOut();

    expect(cacheCleared, isTrue);
    expect(await items.readAll(), isEmpty);
    expect(await cache.read('recent'), isNull);
    expect(await settings.loadThemeMode(), AppThemeMode.dark);
  });
}
