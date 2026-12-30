import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/widgets/error_retry_view.dart';
import 'package:campus_lost/core/widgets/loading_view.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/review_claims/presentation/review_claims_screen.dart';

ItemReport _open() => ItemReport(
  id: 'open-1',
  type: ReportType.found,
  title: 'Silver key',
  description: 'One key.',
  category: ItemCategory.keys,
  location: '4 Kilo',
  handoverPoint: 'Guard desk',
  reporterId: 'finder',
  createdAt: DateTime(2026, 12, 1),
);

class _Items extends InMemoryItemRepository {
  _Items(this.load);

  Future<List<ItemReport>> Function() load;
  bool failWrite = false;
  final updates = <ItemStatus>[];

  @override
  Future<List<ItemReport>> getAll() => load();

  @override
  Future<ItemReport> updateStatus(String id, ItemStatus status) async {
    if (failWrite) throw const NetworkException('Offline');
    updates.add(status);
    load = () async => [_open().copyWith(status: status)];
    return _open().copyWith(status: status);
  }
}

Future<void> _pump(WidgetTester tester, _Items items) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(
          const AuthUser(
            id: 'custodian-1',
            fullName: 'Custodian',
            email: 'custodian@aau.edu.et',
            isCustodian: true,
          ),
        ),
        itemRepositoryProvider.overrideWithValue(items),
        claimRepositoryProvider.overrideWithValue(InMemoryClaimRepository()),
      ],
      child: const MaterialApp(home: ReviewClaimsScreen()),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('Receipts'));
  await tester.pump();
}

void main() {
  testWidgets('receipts show loading', (tester) async {
    final pending = Completer<List<ItemReport>>();

    await _pump(tester, _Items(() => pending.future));

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('receipts show an empty state', (tester) async {
    await _pump(tester, _Items(() async => []));
    await tester.pumpAndSettle();

    expect(find.text('No items awaiting receipt.'), findsOneWidget);
  });

  testWidgets('receipts show an error and retry', (tester) async {
    final items = _Items(() async => throw const NetworkException('Offline'));
    await _pump(tester, items);
    await tester.pumpAndSettle();
    expect(find.byType(ErrorRetryView), findsOneWidget);

    items.load = () async => [_open()];
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Silver key'), findsOneWidget);
  });

  testWidgets('confirming receipt moves the item to held', (tester) async {
    final items = _Items(() async => [_open()]);
    await _pump(tester, items);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm receipt'));
    await tester.pumpAndSettle();

    expect(items.updates, [ItemStatus.held]);
    expect(find.text('Receipt confirmed.'), findsOneWidget);
    expect(find.text('No items awaiting receipt.'), findsOneWidget);
  });

  testWidgets('a failed write does not report success', (tester) async {
    final items = _Items(() async => [_open()])..failWrite = true;
    await _pump(tester, items);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm receipt'));
    await tester.pumpAndSettle();

    expect(find.text('Receipt confirmed.'), findsNothing);
    expect(find.text('Could not confirm receipt. Try again.'), findsOneWidget);
    expect(find.text('Silver key'), findsOneWidget);
  });
}
