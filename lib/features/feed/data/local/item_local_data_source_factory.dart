import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';

import 'item_local_data_source_factory_stub.dart'
    if (dart.library.io) 'item_local_data_source_factory_io.dart'
    as platform;

ItemLocalDataSource createItemLocalDataSource() {
  return platform.createItemLocalDataSource();
}

void closeItemLocalDataSource(ItemLocalDataSource source) {
  platform.closeItemLocalDataSource(source);
}
