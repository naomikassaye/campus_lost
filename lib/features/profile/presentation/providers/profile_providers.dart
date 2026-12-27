import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/profile/data/shared_preferences_cache_maintenance.dart';
import 'package:campus_lost/features/profile/data/combined_cache_maintenance.dart';
import 'package:campus_lost/features/profile/domain/cache_maintenance.dart';

final cacheMaintenanceProvider = Provider<CacheMaintenance>((ref) {
  final repository = ref.watch(itemRepositoryProvider);

  return CombinedCacheMaintenance(
    SharedPreferencesCacheMaintenance(),
    ref.watch(itemLocalDataSourceProvider),
    itemRepository: repository is CachedItemRepository ? repository : null,
  );
});
