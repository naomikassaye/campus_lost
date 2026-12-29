import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/core/theme/app_theme.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/item_details/presentation/item_details_screen.dart';
import 'package:campus_lost/features/my_activity/presentation/my_activity_screen.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/found_link_provider.dart';
import 'package:campus_lost/features/report_item/presentation/report_item_screen.dart';

import '../../helpers/report_draft_fakes.dart';

class _Items extends Fake implements ItemRepository {
  _Items(this.items);

  final List<ItemReport> items;

  @override
  Future<List<ItemReport>> getAll() async => List.of(items);
}

ItemReport _item(
  String id,
  ReportType type,
  String reporterId, {
  String? matchedItemId,
}) => ItemReport(
  id: id,
  type: type,
  title: 'Keys with a long title $id',
  description: 'Test item',
  category: ItemCategory.keys,
  location: '4 Kilo',
  reporterId: reporterId,
  createdAt: DateTime(2026),
  matchedItemId: matchedItemId,
);

final _lost = _item('lost-1', ReportType.lost, 'owner');
final _found = _item(
  'found-1',
  ReportType.found,
  'finder',
  matchedItemId: 'lost-1',
);

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  required String userId,
  required List<ItemReport> items,
  double width = 360,
  double textScale = 1,
  ThemeMode mode = ThemeMode.light,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 2000);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...draftTestOverrides,
        firebaseEnabledProvider.overrideWithValue(false),
        currentUserProvider.overrideWithValue(
          AuthUser(
            id: userId,
            fullName: 'Test Student',
            email: 'student@aau.edu.et',
          ),
        ),
        itemRepositoryProvider.overrideWithValue(_Items(items)),
        claimRepositoryProvider.overrideWithValue(InMemoryClaimRepository()),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('pull to refresh shows a match that arrived later', (
    tester,
  ) async {
    final items = [_lost];
    await _pump(
      tester,
      const MyActivityScreen(),
      userId: 'owner',
      items: items,
    );
    expect(find.text('Possible match'), findsNothing);

    items.add(_found);
    await tester.fling(find.byType(ListView), const Offset(0, 600), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Possible match'), findsOneWidget);
  });

  for (final width in [360.0, 900.0]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final label = '${width.round()} dp, 200% text, ${mode.name}';

      testWidgets('match badge fits at $label', (tester) async {
        await _pump(
          tester,
          const MyActivityScreen(),
          userId: 'owner',
          items: [_lost, _found],
          width: width,
          textScale: 2,
          mode: mode,
        );

        expect(find.text('Possible match'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('I found this fits at $label', (tester) async {
        await _pump(
          tester,
          const ItemDetailsScreen(itemId: 'lost-1'),
          userId: 'finder',
          items: [_lost],
          width: width,
          textScale: 2,
          mode: mode,
        );

        expect(find.text('I found this'), findsOneWidget);
        await tester.tap(find.text('I found this'));
        await tester.pumpAndSettle();
        expect(find.text('Continue'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('linked report notice fits at $label', (tester) async {
        await _pump(
          tester,
          const ReportItemScreen(),
          userId: 'finder',
          items: [_lost],
          width: width,
          textScale: 2,
          mode: mode,
        );

        ProviderScope.containerOf(tester.element(find.byType(ReportItemScreen)))
            .read(foundLinkRequestProvider.notifier)
            .set(_lost);
        await tester.pumpAndSettle();

        expect(find.text('Linked to a lost report'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
