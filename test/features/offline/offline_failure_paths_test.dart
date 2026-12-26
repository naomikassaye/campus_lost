import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_local_data_source.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/data/local/drift_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/profile/data/combined_cache_maintenance.dart';
import 'package:campus_lost/features/profile/domain/cache_maintenance.dart';
import 'package:campus_lost/features/report_item/data/local/pending_submission_store.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

ItemReport _item(String id) => ItemReport(
  id: id,
  type: ReportType.found,
  title: 'Keys',
  description: 'A set of keys',
  category: ItemCategory.keys,
  location: '4 Kilo',
  reporterId: 'user-1',
  createdAt: DateTime(2026, 1, 1),
);

Matcher _errorContaining(String text) =>
    throwsA(predicate((Object? error) => '$error'.contains(text)));

class _OfflineRepository extends InMemoryItemRepository {
  @override
  Future<List<ItemReport>> getAll() async {
    throw const NetworkException('Offline');
  }
}

class _UnreadableCache extends InMemoryItemLocalDataSource {
  @override
  Future<List<ItemReport>> readAll() async {
    throw StateError('Cache read failed');
  }
}

class _FailingPreferencesCache implements CacheMaintenance {
  @override
  Future<void> save(String key, String value) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> clear() async {
    throw StateError('Preference clear failed');
  }
}

void main() {
  group('Drift failures', () {
    late AppDatabase database;

    setUp(() => database = AppDatabase.forTesting());
    tearDown(() => database.close());

    Future<void> dropTable(String name) =>
        database.customStatement('DROP TABLE $name');

    test('cache read and write errors reach the caller', () async {
      final source = DriftItemLocalDataSource(database);
      await dropTable(database.cachedItems.actualTableName);

      await expectLater(source.readAll(), _errorContaining('no such table'));
      await expectLater(
        source.upsert(_item('1')),
        _errorContaining('no such table'),
      );
      await expectLater(source.clear(), _errorContaining('no such table'));
    });

    test('a failed replaceAll keeps the previous cache', () async {
      final source = DriftItemLocalDataSource(database);
      await source.replaceAll([_item('old')]);
      await database.customStatement(
        'CREATE TRIGGER block_insert BEFORE INSERT ON '
        '${database.cachedItems.actualTableName} '
        "BEGIN SELECT RAISE(ABORT, 'blocked'); END",
      );

      await expectLater(
        source.replaceAll([_item('new')]),
        _errorContaining('blocked'),
      );

      expect((await source.readAll()).map((item) => item.id), ['old']);
    });

    test('draft save, load and clear errors reach the caller', () async {
      final drafts = ReportDraftLocalDataSource(database, 'user-1');
      await dropTable(database.reportDrafts.actualTableName);

      await expectLater(
        drafts.save(
          reportType: 'found',
          title: 'Keys',
          description: '',
          location: '',
          handoverPoint: '',
        ),
        _errorContaining('no such table'),
      );
      await expectLater(drafts.load(), _errorContaining('no such table'));
      await expectLater(drafts.clear(), _errorContaining('no such table'));
    });
  });

  test('offline with an unreadable cache reports the cache error', () async {
    final repository = CachedItemRepository(
      _OfflineRepository(),
      _UnreadableCache(),
    );

    await expectLater(repository.getAll(), throwsStateError);
  });

  test('a failed preference clear stops before the item cache', () async {
    final items = InMemoryItemLocalDataSource();
    await items.upsert(_item('kept'));
    final maintenance = CombinedCacheMaintenance(
      _FailingPreferencesCache(),
      items,
    );

    await expectLater(maintenance.clear(), throwsStateError);

    expect(await items.readAll(), hasLength(1));
  });

  test('a corrupted pending submission is reported', () async {
    SharedPreferences.setMockInitialValues({
      'pending_report_user-1': 'not json',
    });

    await expectLater(
      SharedPreferencesPendingSubmissionStore().load('user-1'),
      throwsFormatException,
    );
  });
}
