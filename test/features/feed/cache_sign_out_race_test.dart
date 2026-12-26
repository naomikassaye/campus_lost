import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';

class _SlowRemote implements ItemRepository {
  final response = Completer<List<ItemReport>>();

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
  Future<void> clear() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a request started before clearing does not refill the cache', () async {
    final remote = _SlowRemote();
    final local = _SpyLocal();
    final repository = CachedItemRepository(remote, local);

    final request = repository.getAll();
    await repository.clearCache(local.clear);

    remote.response.complete(<ItemReport>[]);
    await request;

    expect(local.saves, 0);
  });
}
