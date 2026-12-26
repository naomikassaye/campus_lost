import 'package:drift/drift.dart';

@DataClassName('CachedItemRow')
class CachedItems extends Table {
  TextColumn get id => text()();

  TextColumn get type => text()();

  TextColumn get title => text()();

  TextColumn get description => text()();

  TextColumn get category => text()();

  TextColumn get location => text()();

  TextColumn get handoverPoint => text().nullable()();

  TextColumn get imageUrl => text().nullable()();

  TextColumn get reporterId => text()();

  IntColumn get createdAt => integer().map(const DateTimeConverter())();

  TextColumn get status => text()();

  TextColumn get matchedItemId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DateTimeConverter extends TypeConverter<DateTime, int> {
  const DateTimeConverter();

  @override
  DateTime fromSql(int value) => DateTime.fromMillisecondsSinceEpoch(value);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}
