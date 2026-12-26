import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/data/local/drift_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';

ItemLocalDataSource createItemLocalDataSource() {
  return DriftItemLocalDataSource(AppDatabase());
}

void closeItemLocalDataSource(ItemLocalDataSource source) {
  if (source is DriftItemLocalDataSource) {
    source.database.close();
  }
}
