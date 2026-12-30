// Receipt-before-approval, Receipts controls and the campus filter.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/theme/app_theme.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/review_claims/presentation/review_claims_screen.dart';

const _custodian = AuthUser(
  id: 'custodian-1',
  fullName: 'Test Custodian',
  email: 'custodian@aau.edu.et',
  isCustodian: true,
);

/// The seeded claimed item set ([status]) so receipt can be tested.
class _Items extends InMemoryItemRepository {
  _Items(this.status);

  ItemStatus status;

  @override
  Future<List<ItemReport>> getAll() async => [
    for (final item in await super.getAll())
      item.id == 'item-2' ? item.copyWith(status: status) : item,
  ];

  @override
  Future<ItemReport> updateStatus(String id, ItemStatus next) async {
    status = next;
    return (await getAll()).firstWhere((item) => item.id == id);
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  required double width,
  required double scale,
  required ThemeMode mode,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 915);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(_custodian),
        itemRepositoryProvider.overrideWithValue(_Items(ItemStatus.open)),
        claimRepositoryProvider.overrideWithValue(InMemoryClaimRepository()),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _check(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [360.0, 900.0]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final scale in [1.0, 2.0]) {
        final label =
            '${width.round()}dp ${mode.name} ${(scale * 100).round()}%';

        testWidgets('receipt before approval - $label', (tester) async {
          final semantics = tester.ensureSemantics();
          await _pump(
            tester,
            const ReviewClaimsScreen(),
            width: width,
            scale: scale,
            mode: mode,
          );

          final approve = find.byKey(const Key('approve-claim-1'));
          await tester.scrollUntilVisible(
            approve,
            200,
            scrollable: find.byType(Scrollable).last,
          );
          expect(tester.widget<FilledButton>(approve).onPressed, isNull);
          expect(find.textContaining('Confirm receipt under'), findsOneWidget);
          await _check(tester);

          await _tap(tester, find.text('Receipts'));
          await _check(tester);
          await _tap(tester, find.byKey(const Key('receipt-item-2')));
          expect(find.text('Receipt confirmed.'), findsOneWidget);

          semantics.dispose();
        });

        testWidgets('campus filter - $label', (tester) async {
          final semantics = tester.ensureSemantics();
          await _pump(
            tester,
            const FeedScreen(),
            width: width,
            scale: scale,
            mode: mode,
          );
          await _check(tester);

          await _tap(tester, find.text('All campuses'));
          await _tap(tester, find.text('6 Kilo').last);
          expect(find.text('Black wallet'), findsNothing);
          await _check(tester);

          semantics.dispose();
        });
      }
    }
  }
}
