import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'cached_items.dart';
import '../../../report_item/data/local/report_drafts.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [CachedItems, ReportDrafts])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting() : super(NativeDatabase.memory());

  AppDatabase.forFile(File file)
    : super(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 3;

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
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();

    final file = File(p.join(directory.path, 'campus_lost.sqlite'));

    return NativeDatabase.createInBackground(file);
  });
}
