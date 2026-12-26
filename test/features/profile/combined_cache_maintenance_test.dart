import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/data/local/drift_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/profile/data/combined_cache_maintenance.dart';
import 'package:campus_lost/features/profile/data/shared_preferences_cache_maintenance.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late DriftItemLocalDataSource itemCache;
  late CombinedCacheMaintenance maintenance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = AppDatabase.forTesting();
    itemCache = DriftItemLocalDataSource(database);

    maintenance = CombinedCacheMaintenance(
      SharedPreferencesCacheMaintenance(),
      itemCache,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('clears Drift items and preference cache but preserves theme', () async {
    final item = ItemReport(
      id: 'item-1',
      type: ReportType.found,
      title: 'Keys',
      description: 'Found keys',
      category: ItemCategory.keys,
      location: '4 Kilo',
      reporterId: 'user-1',
      createdAt: DateTime(2026, 1, 1),
    );

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('theme_mode', 'dark');

    await itemCache.upsert(item);
    await maintenance.save('drafts', 'cached draft');
    await maintenance.save('items', 'cached item list');

    await maintenance.clear();

    expect(await itemCache.readAll(), isEmpty);
    expect(await maintenance.read('drafts'), isNull);
    expect(await maintenance.read('items'), isNull);
    expect(preferences.getString('theme_mode'), 'dark');
  });
}
