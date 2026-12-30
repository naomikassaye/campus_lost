import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/data/firestore_item_repository.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/data/local/item_local_data_source_factory.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';

final itemLocalDataSourceProvider = Provider<ItemLocalDataSource>((ref) {
  final source = createItemLocalDataSource();

  ref.onDispose(() {
    closeItemLocalDataSource(source);
  });

  return source;
});

final remoteItemRepositoryProvider = Provider<ItemRepository>((ref) {
  if (!ref.watch(firebaseEnabledProvider)) return InMemoryItemRepository();
  return FirestoreItemRepository(ref.watch(firestoreProvider));
});

final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  final remote = ref.watch(remoteItemRepositoryProvider);

  if (!ref.watch(firebaseEnabledProvider)) return remote;

  return CachedItemRepository(remote, ref.watch(itemLocalDataSourceProvider));
});

class ItemsNotifier extends AsyncNotifier<List<ItemReport>> {
  @override
  Future<List<ItemReport>> build() {
    // An unverified account may not read items yet.
    final userId = ref.watch(
      currentUserProvider.select(
        (user) => user != null && user.isEmailVerified ? user.id : null,
      ),
    );
    if (ref.watch(firebaseEnabledProvider) && userId == null) {
      return Future.value(const <ItemReport>[]);
    }
    return ref.watch(itemRepositoryProvider).getAll();
  }

  Future<void> add(ItemReport item) async {
    await ref.read(itemRepositoryProvider).add(item);
    await _refresh();
  }

  Future<void> updateStatus(String id, ItemStatus status) async {
    await ref.read(itemRepositoryProvider).updateStatus(id, status);
    await _refresh();
  }

  Future<void> _refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {}
  }
}

final itemsProvider = AsyncNotifierProvider<ItemsNotifier, List<ItemReport>>(
  ItemsNotifier.new,
  retry: (_, _) => null,
);

final itemByIdProvider = Provider.family<AsyncValue<ItemReport?>, String>((
  ref,
  id,
) {
  return ref
      .watch(itemsProvider)
      .whenData((items) => items.where((i) => i.id == id).firstOrNull);
});
