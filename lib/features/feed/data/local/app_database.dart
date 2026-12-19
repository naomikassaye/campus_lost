import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'cached_items.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [CachedItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // In-memory database for unit tests.
  AppDatabase.forTesting() : super(NativeDatabase.memory());

  // File-backed database for persistence tests.
  AppDatabase.forFile(File file)
    : super(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Add database migrations here when the schema changes.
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
