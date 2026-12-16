import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';

/// A fake of the Drift cache for tests.
class InMemoryItemLocalDataSource implements ItemLocalDataSource {
  final Map<String, ItemReport> _rows = {};

  List<ItemReport> _newestFirst(Iterable<ItemReport> items) =>
      items.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  void _trimCache() {
    final latest = _newestFirst(_rows.values).take(maxCachedItems).toList();

    _rows
      ..clear()
      ..addEntries(latest.map((item) => MapEntry(item.id, item)));
  }

  @override
  Future<List<ItemReport>> readAll() async => _newestFirst(_rows.values);

  @override
  Future<void> replaceAll(List<ItemReport> items) async {
    _rows
      ..clear()
      ..addEntries(items.map((item) => MapEntry(item.id, item)));

    _trimCache();
  }

  @override
  Future<void> upsert(ItemReport item) async {
    _rows[item.id] = item;
    _trimCache();
  }

  @override
  Future<void> clear() async => _rows.clear();
}
