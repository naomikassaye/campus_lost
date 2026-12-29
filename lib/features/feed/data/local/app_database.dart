import 'dart:io';

import 'package:drift/drift.dart';

import 'cached_items.dart';
import 'database_connection.dart';
import '../../../report_item/data/local/report_drafts.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [CachedItems, ReportDrafts])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openAppConnection());

  AppDatabase.forTesting() : super(openMemoryConnection());

  AppDatabase.forFile(File file) : super(openFileConnection(file));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(reportDrafts);
      }
      if (from < 3) {
        await m.addColumn(cachedItems, cachedItems.matchedItemId);
      }
      // Version 1 has just created this table with the new column.
      if (from >= 2 && from < 4) {
        await m.addColumn(reportDrafts, reportDrafts.matchedItemId);
      }
    },
  );
}
