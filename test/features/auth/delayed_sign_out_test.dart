import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/profile/data/in_memory_cache_maintenance.dart';
import 'package:campus_lost/features/profile/presentation/providers/profile_providers.dart';

class _SlowAuth extends InMemoryAuthRepository {
  final started = Completer<void>();
  final finish = Completer<void>();

  @override
  Future<void> signOut() async {
    started.complete();
    await finish.future;
    await super.signOut();
  }
}

class _Remote implements ItemRepository {
  Completer<List<ItemReport>> response = Completer<List<ItemReport>>();

  @override
  Future<List<ItemReport>> getAll() => response.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SpyLocal implements ItemLocalDataSource {
  int saves = 0;

  @override
  Future<void> replaceAll(List<ItemReport> items) async {
    saves++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('requests made during sign-out never refill the cache', () async {
    final auth = _SlowAuth();
    final remote = _Remote();
    final local = _SpyLocal();
    final repository = CachedItemRepository(remote, local);

    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        itemRepositoryProvider.overrideWithValue(repository),
        cacheMaintenanceProvider.overrideWithValue(InMemoryCacheMaintenance()),
      ],
    );

    final signOut = container.read(authControllerProvider.notifier).signOut();
    await auth.started.future;

    // One request finishes during sign-out.
    final during = repository.getAll();
    remote.response.complete(<ItemReport>[]);
    await during;

    // Another starts during sign-out and finishes after it.
    remote.response = Completer<List<ItemReport>>();
    final late = repository.getAll();

    auth.finish.complete();
    await signOut;
    remote.response.complete(<ItemReport>[]);
    await late;

    expect(local.saves, 0);

    // Caching works again after sign-out has finished.
    remote.response = Completer<List<ItemReport>>()..complete(<ItemReport>[]);
    await repository.getAll();
    expect(local.saves, 1);
  });
}
