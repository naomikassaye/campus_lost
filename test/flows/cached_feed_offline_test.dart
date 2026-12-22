import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/theme/theme_mode_provider.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_local_data_source.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/profile/data/in_memory_settings_repository.dart';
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
  bool offline = true;

  @override
  Future<List<ItemReport>> getAll() async {
    if (offline) throw const NetworkException('Offline');
    return [_item()];
  }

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
    expect(find.text('Offline'), findsNothing);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('feed shows retry when remote fails and cache is empty', (
    tester,
  ) async {
    final remote = _OfflineRemoteRepository();
    final repository = CachedItemRepository(
      remote,
      InMemoryItemLocalDataSource(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [itemRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: FeedScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    remote.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Cached wallet'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  test('saved theme is applied after a restart', () async {
    final store = InMemorySettingsRepository();
    final overrides = [settingsRepositoryProvider.overrideWithValue(store)];

    final first = ProviderContainer.test(overrides: overrides);

    await first.read(themeModeProvider.notifier).setMode(ThemeMode.dark);
    first.dispose();

    final second = ProviderContainer.test(overrides: overrides);

    second.read(themeModeProvider);
    await Future<void>.delayed(Duration.zero);

    expect(second.read(themeModeProvider), ThemeMode.dark);

    second.dispose();
  });
}
