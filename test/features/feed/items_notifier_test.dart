import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';

class _Repo extends InMemoryItemRepository {
  int reads = 0;
  bool failReads = false;

  @override
  Future<List<ItemReport>> getAll() {
    reads++;
    if (failReads) return Future.error(Exception('refresh failed'));
    return super.getAll();
  }
}

ProviderContainer _container(_Repo repo, {required bool firebase}) {
  final container = ProviderContainer.test(
    overrides: [
      firebaseEnabledProvider.overrideWithValue(firebase),
      currentUserProvider.overrideWithValue(null),
      itemRepositoryProvider.overrideWithValue(repo),
    ],
  );
  container.listen(itemsProvider, (_, _) {});
  return container;
}

void main() {
  test('signed out with Firebase does not fetch', () async {
    final repo = _Repo();
    final container = _container(repo, firebase: true);

    expect(await container.read(itemsProvider.future), isEmpty);
    expect(repo.reads, 0);
  });

  test('a failed refresh does not fail a successful write', () async {
    final repo = _Repo();
    final container = _container(repo, firebase: false);
    await container.read(itemsProvider.future);
    repo.failReads = true;

    await container
        .read(itemsProvider.notifier)
        .updateStatus('item-3', ItemStatus.claimed);

    expect((await repo.getById('item-3'))?.status, ItemStatus.claimed);
    expect(container.read(itemsProvider).hasError, isTrue);
  });
}
