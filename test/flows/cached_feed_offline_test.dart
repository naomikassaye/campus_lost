import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

ItemReport _item() => ItemReport(
  id: 'cached-1',
  type: ReportType.found,
  title: 'Cached wallet',
  description: 'A wallet stored in local cache',
  category: ItemCategory.ids,
  location: '4 Kilo',
  reporterId: 'user-1',
  createdAt: DateTime(2026, 1, 1),
);

class _OfflineRemoteRepository implements ItemRepository {
  @override
  Future<List<ItemReport>> getAll() async =>
      throw const NetworkException('Offline');

  @override
  Future<ItemReport?> getById(String id) async => null;

  @override
  Future<ItemReport> add(ItemReport item) async => item;

  @override
  Future<ItemReport> updateStatus(String id, ItemStatus status) async =>
      throw UnimplementedError();
}

void main() {
  testWidgets('feed displays cached items when remote fetch fails', (
    tester,
  ) async {
    final local = InMemoryItemLocalDataSource();
    await local.upsert(_item());

    final repository = CachedItemRepository(_OfflineRemoteRepository(), local);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [itemRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: FeedScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Cached wallet'), findsOneWidget);
    expect(find.text('Could not load items.'), findsNothing);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('feed shows retry when remote fails and cache is empty', (
    tester,
  ) async {
    final repository = CachedItemRepository(
      _OfflineRemoteRepository(),
      InMemoryItemLocalDataSource(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [itemRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: FeedScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Could not load items.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
