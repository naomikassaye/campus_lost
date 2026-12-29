import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/my_activity/presentation/my_activity_screen.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

class _Items extends Fake implements ItemRepository {
  _Items(this.items);

  final List<ItemReport> items;

  @override
  Future<List<ItemReport>> getAll() async => items;
}

ItemReport _item(
  String id,
  ReportType type,
  String reporterId, {
  String? matchedItemId,
}) => ItemReport(
  id: id,
  type: type,
  title: id,
  description: 'Test item',
  category: ItemCategory.keys,
  location: '4 Kilo',
  reporterId: reporterId,
  createdAt: DateTime(2026),
  matchedItemId: matchedItemId,
);

Future<void> _open(
  WidgetTester tester,
  String userId,
  List<ItemReport> items,
) async {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const MyActivityScreen()),
      GoRoute(
        path: '/items/:itemId',
        builder: (_, state) =>
            Text('details ${state.pathParameters['itemId']}'),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(
          AuthUser(
            id: userId,
            fullName: 'Test Student',
            email: 'student@aau.edu.et',
          ),
        ),
        itemRepositoryProvider.overrideWith((ref) => _Items(items)),
        claimRepositoryProvider.overrideWith(
          (ref) => InMemoryClaimRepository(),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final lost = _item('lost-1', ReportType.lost, 'owner');
  final found = _item(
    'found-1',
    ReportType.found,
    'finder',
    matchedItemId: 'lost-1',
  );

  testWidgets('owner sees the badge and opens the found report', (
    tester,
  ) async {
    await _open(tester, 'owner', [lost, found]);

    expect(find.text('Possible match'), findsOneWidget);

    await tester.tap(find.text('View found item: found-1'));
    await tester.pumpAndSettle();

    expect(find.text('details found-1'), findsOneWidget);
  });

  testWidgets('two links show one badge', (tester) async {
    await _open(tester, 'owner', [
      lost,
      found,
      _item('found-2', ReportType.found, 'finder', matchedItemId: 'lost-1'),
    ]);

    expect(find.text('Possible match'), findsOneWidget);
    expect(find.textContaining('View found item'), findsNWidgets(2));
  });

  testWidgets('no link means no badge', (tester) async {
    await _open(tester, 'owner', [
      lost,
      _item('found-1', ReportType.found, 'finder'),
    ]);

    expect(find.text('Possible match'), findsNothing);
  });

  testWidgets('the finder does not see the owner badge', (tester) async {
    await _open(tester, 'finder', [lost, found]);

    expect(find.text('Possible match'), findsNothing);
    expect(find.text('lost-1'), findsNothing);
  });

  testWidgets('a returned found report shows no badge', (tester) async {
    await _open(tester, 'owner', [
      lost,
      found.copyWith(status: ItemStatus.returned),
    ]);

    expect(find.text('Possible match'), findsNothing);
    expect(find.textContaining('View found item'), findsNothing);
  });
}
