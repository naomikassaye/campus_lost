import 'package:campus_lost/features/feed/data/in_memory_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';

ItemLocalDataSource createItemLocalDataSource() {
  return InMemoryItemLocalDataSource();
}

void closeItemLocalDataSource(ItemLocalDataSource source) {}
