import 'package:drift/drift.dart';

@DataClassName('ReportDraftRow')
class ReportDrafts extends Table {
  TextColumn get id => text()();

  TextColumn get reportType => text()();

  TextColumn get title => text()();

  TextColumn get description => text()();

  TextColumn get category => text().nullable()();

  TextColumn get location => text()();

  TextColumn get handoverPoint => text()();

  TextColumn get imagePath => text().nullable()();

  TextColumn get matchedItemId => text().nullable()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
