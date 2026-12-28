import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/item_details/presentation/item_details_screen.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/found_link_provider.dart';

class _Items extends Fake implements ItemRepository {
  _Items(this.item);

  final ItemReport item;

  @override
  Future<List<ItemReport>> getAll() async => [item];
}

final _lost = ItemReport(
  id: 'lost-1',
  type: ReportType.lost,
  title: 'Keys',
  description: 'A set of keys',
  category: ItemCategory.keys,
  location: '4 Kilo',
  reporterId: 'owner',
  createdAt: DateTime(2026),
);

Future<void> _open(
  WidgetTester tester,
  ItemReport item, {
  String? userId = 'finder',
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const ItemDetailsScreen(itemId: 'lost-1'),
      ),
      GoRoute(path: '/report', builder: (_, _) => const Text('report screen')),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(
          userId == null
              ? null
              : AuthUser(
                  id: userId,
                  fullName: 'Test Student',
                  email: 'student@aau.edu.et',
                ),
        ),
        itemRepositoryProvider.overrideWith((ref) => _Items(item)),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a finder sees the button on an open lost item', (tester) async {
    await _open(tester, _lost);

    expect(find.text('I found this'), findsOneWidget);
  });

  final hidden = <String, (ItemReport, String?)>{
    'the owner': (_lost, 'owner'),
    'a signed-out visitor': (_lost, null),
    'a found item': (_lost.copyWith(type: ReportType.found), 'finder'),
    'a closed item': (
      _lost.copyWith(
        status: ItemStatus.values.firstWhere((s) => s != ItemStatus.open),
      ),
      'finder',
    ),
  };

  for (final entry in hidden.entries) {
    testWidgets('no button for ${entry.key}', (tester) async {
      final (item, userId) = entry.value;
      await _open(tester, item, userId: userId);

      expect(find.text('Keys'), findsOneWidget);
      expect(find.text('I found this'), findsNothing);
    });
  }

  testWidgets('Cancel does nothing', (tester) async {
    await _open(tester, _lost);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ItemDetailsScreen)),
    );

    await tester.tap(find.text('I found this'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(ItemDetailsScreen), findsOneWidget);
    expect(container.read(foundLinkRequestProvider), isNull);
  });

  testWidgets('Continue opens Report with the lost item', (tester) async {
    await _open(tester, _lost);

    await tester.tap(find.text('I found this'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.text('report screen')),
    );
    expect(container.read(foundLinkRequestProvider)?.id, 'lost-1');
  });
}
