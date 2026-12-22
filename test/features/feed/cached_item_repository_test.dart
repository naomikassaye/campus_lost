import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

ItemReport _item(String id, {String title = 'Test item'}) => ItemReport(
  id: id,
  type: ReportType.found,
  title: title,
  description: 'Test description',
  category: ItemCategory.keys,
  location: '4 Kilo',
  reporterId: 'user-1',
  createdAt: DateTime(2026, 1, 1),
);

class _FakeRemoteRepository implements ItemRepository {
  List<ItemReport> items = [];
  NetworkException? getAllError;
  Object? otherError;

  Completer<List<ItemReport>>? delayedGetAll;
  Completer<ItemReport?>? delayedGetById;

  final List<ItemReport> addedItems = [];
  final List<(String, ItemStatus)> statusUpdates = [];

  @override
  Future<List<ItemReport>> getAll() async {
    if (delayedGetAll != null) {
      return delayedGetAll!.future;
    }

    if (getAllError != null) throw getAllError!;
    if (otherError != null) throw otherError!;

    return List<ItemReport>.of(items);
  }

  @override
  Future<ItemReport?> getById(String id) async {
    if (delayedGetById != null) {
      return delayedGetById!.future;
    }

    return items.where((item) => item.id == id).firstOrNull;
  }

  @override
  Future<ItemReport> add(ItemReport item) async {
    final saved = item.copyWith(id: 'remote-${addedItems.length + 1}');
    addedItems.add(saved);
    items.add(saved);
    return saved;
  }

  @override
  Future<ItemReport> updateStatus(String id, ItemStatus status) async {
    statusUpdates.add((id, status));

    final index = items.indexWhere((item) => item.id == id);
    if (index == -1) throw NotFoundException('Item $id was not found.');

    final updated = items[index].copyWith(status: status);
    items[index] = updated;
    return updated;
  }
}

class _FailingLocalDataSource implements ItemLocalDataSource {
  @override
  Future<List<ItemReport>> readAll() async => [];

  @override
  Future<void> replaceAll(List<ItemReport> items) async {
    throw StateError('Cache write failed');
  }

  @override
  Future<void> upsert(ItemReport item) async {
    throw StateError('Cache write failed');
  }

  @override
  Future<void> clear() async {
    throw StateError('Cache clear failed');
  }
}

void main() {
  late _FakeRemoteRepository remote;
  late ItemLocalDataSource local;
  late CachedItemRepository repository;

  setUp(() {
    remote = _FakeRemoteRepository();
    local = InMemoryItemLocalDataSource();
    repository = CachedItemRepository(remote, local);
  });

  test('remote success fills the cache and returns remote items', () async {
    remote.items = [_item('1'), _item('2')];

    final result = await repository.getAll();
    final cached = await local.readAll();

    expect(result.map((item) => item.id), ['1', '2']);
    expect(cached.map((item) => item.id), ['1', '2']);
  });

  test('successful empty remote result clears cache', () async {
    await local.replaceAll([_item('old')]);

    final result = await repository.getAll();

    expect(result, isEmpty);
    expect(await local.readAll(), isEmpty);
  });

  test('network failure returns existing cached items', () async {
    await local.replaceAll([_item('cached')]);
    remote.getAllError = const NetworkException('Offline');

    final result = await repository.getAll();

    expect(result.map((item) => item.id), ['cached']);
  });

  test('network failure with empty cache propagates error', () async {
    remote.getAllError = const NetworkException('Offline');

    await expectLater(repository.getAll(), throwsA(isA<NetworkException>()));
  });

  test('non-network errors propagate without using cache', () async {
    remote.otherError = StateError('Unexpected failure');
    await local.replaceAll([_item('cached')]);

    await expectLater(repository.getAll(), throwsA(isA<StateError>()));
  });

  test('permission errors propagate even when cache has items', () async {
    remote.otherError = const PermissionException('Access denied');
    await local.replaceAll([_item('cached')]);

    await expectLater(repository.getAll(), throwsA(isA<PermissionException>()));
  });

  test('getById writes returned item to cache', () async {
    remote.items = [_item('1')];

    final result = await repository.getById('1');

    expect(result?.id, '1');
    expect((await local.readAll()).single.id, '1');
  });

  test('add writes saved remote item to cache', () async {
    final result = await repository.add(_item('new'));

    expect(result.id, 'remote-1');
    expect((await local.readAll()).single.id, 'remote-1');
    expect(remote.addedItems, hasLength(1));
  });

  test('updateStatus writes updated item to cache', () async {
    remote.items = [_item('1')];

    final result = await repository.updateStatus('1', ItemStatus.held);
    final cached = (await local.readAll()).single;

    expect(result.status, ItemStatus.held);
    expect(cached.status, ItemStatus.held);
    expect(remote.statusUpdates, [('1', ItemStatus.held)]);
  });

  test(
    'stale getAll response cannot overwrite a newer status update',
    () async {
      remote.items = [_item('1')];

      final staleSnapshot = List<ItemReport>.of(remote.items);
      remote.delayedGetAll = Completer<List<ItemReport>>();

      final pendingFetch = repository.getAll();

      await repository.updateStatus('1', ItemStatus.claimed);

      expect((await local.readAll()).single.status, ItemStatus.claimed);

      remote.delayedGetAll!.complete(staleSnapshot);
      await pendingFetch;

      expect((await local.readAll()).single.status, ItemStatus.claimed);
    },
  );

  test('stale getAll response cannot remove a newly added item', () async {
    remote.items = [_item('existing')];

    // Seed the cache before starting the delayed fetch.
    await local.replaceAll([_item('existing')]);

    final staleSnapshot = List<ItemReport>.of(remote.items);
    remote.delayedGetAll = Completer<List<ItemReport>>();

    final pendingFetch = repository.getAll();

    final addedItem = await repository.add(_item('new'));

    expect(
      (await local.readAll()).map((item) => item.id),
      contains(addedItem.id),
    );

    remote.delayedGetAll!.complete(staleSnapshot);
    await pendingFetch;

    final cachedItems = await local.readAll();

    expect(cachedItems.map((item) => item.id), contains('existing'));
    expect(cachedItems.map((item) => item.id), contains(addedItem.id));
  });

  test(
    'stale getById response cannot overwrite a newer status update',
    () async {
      final originalItem = _item('1');
      remote.items = [originalItem];
      await local.replaceAll([originalItem]);

      remote.delayedGetById = Completer<ItemReport?>();

      final pendingFetch = repository.getById('1');

      await repository.updateStatus('1', ItemStatus.claimed);

      expect((await local.readAll()).single.status, ItemStatus.claimed);

      // Complete the older fetch with its stale held-status item.
      remote.delayedGetById!.complete(originalItem);
      await pendingFetch;

      // The stale response must not overwrite the newer cached status.
      expect((await local.readAll()).single.status, ItemStatus.claimed);
    },
  );

  test('getAll returns remote items when cache write fails', () async {
    remote.items = [_item('remote')];
    final failingRepository = CachedItemRepository(
      remote,
      _FailingLocalDataSource(),
    );

    final result = await failingRepository.getAll();

    expect(result.map((item) => item.id), ['remote']);
  });

  test('getById returns remote item when cache write fails', () async {
    remote.items = [_item('remote')];
    final failingRepository = CachedItemRepository(
      remote,
      _FailingLocalDataSource(),
    );

    final result = await failingRepository.getById('remote');

    expect(result?.id, 'remote');
  });

  test('add returns saved item when cache write fails', () async {
    final failingRepository = CachedItemRepository(
      remote,
      _FailingLocalDataSource(),
    );

    final result = await failingRepository.add(_item('new'));

    expect(result.id, 'remote-1');
    expect(remote.addedItems, hasLength(1));
  });

  test('updateStatus returns updated item when cache write fails', () async {
    remote.items = [_item('1')];
    final failingRepository = CachedItemRepository(
      remote,
      _FailingLocalDataSource(),
    );

    final result = await failingRepository.updateStatus('1', ItemStatus.held);

    expect(result.status, ItemStatus.held);
    expect(remote.statusUpdates, [('1', ItemStatus.held)]);
  });
}
