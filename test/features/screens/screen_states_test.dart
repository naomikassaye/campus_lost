import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/widgets/error_retry_view.dart';
import 'package:campus_lost/core/widgets/loading_view.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/domain/claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/item_details/presentation/item_details_screen.dart';
import 'package:campus_lost/features/my_activity/presentation/my_activity_screen.dart';
import 'package:campus_lost/features/review_claims/presentation/review_claims_screen.dart';

const _custodian = AuthUser(
  id: 'custodian-1',
  fullName: 'Test Custodian',
  email: 'custodian@aau.edu.et',
  isCustodian: true,
);

class _Items extends InMemoryItemRepository {
  _Items(this.load);

  Future<List<ItemReport>> Function() load;

  @override
  Future<List<ItemReport>> getAll() => load();
}

class _NoClaims implements ClaimRepository {
  @override
  Future<List<ClaimRequest>> getAll() async => [];

  @override
  Future<List<ClaimRequest>> getForUser(String userId) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Claims extends _NoClaims {
  _Claims(this.load);

  Future<List<ClaimRequest>> Function() load;

  @override
  Future<List<ClaimRequest>> getAll() => load();

  @override
  Future<List<ClaimRequest>> getForUser(String userId) => load();
}

Widget _app(Widget screen, _Items items, [ClaimRepository? claims]) =>
    ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(_custodian),
        itemRepositoryProvider.overrideWithValue(items),
        claimRepositoryProvider.overrideWithValue(claims ?? _NoClaims()),
      ],
      child: MaterialApp(home: screen),
    );

void main() {
  final screens = <String, (Widget, String)>{
    'Feed': (const FeedScreen(), 'No items have been reported yet.'),
    'Item details': (
      const ItemDetailsScreen(itemId: 'missing'),
      'Item not found.',
    ),
    'My activity': (
      const MyActivityScreen(),
      'You have not reported any items yet.',
    ),
    'Review claims': (const ReviewClaimsScreen(), 'No pending claims.'),
  };

  for (final MapEntry(key: name, value: (screen, emptyText))
      in screens.entries) {
    group(name, () {
      testWidgets('shows loading', (tester) async {
        final pending = Completer<List<ItemReport>>();

        await tester.pumpWidget(_app(screen, _Items(() => pending.future)));
        await tester.pump();

        expect(find.byType(LoadingView), findsOneWidget);
      });

      testWidgets('shows an error and recovers on Retry', (tester) async {
        final items = _Items(() async {
          throw const NetworkException('Offline');
        });

        await tester.pumpWidget(_app(screen, items));
        await tester.pumpAndSettle();
        expect(find.byType(ErrorRetryView), findsOneWidget);

        items.load = () async => [];
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(find.byType(ErrorRetryView), findsNothing);
        expect(find.text(emptyText), findsOneWidget);
      });

      testWidgets('shows the empty state', (tester) async {
        await tester.pumpWidget(_app(screen, _Items(() async => [])));
        await tester.pumpAndSettle();

        expect(find.text(emptyText), findsOneWidget);
      });
    });
  }

  for (final screen in const [MyActivityScreen(), ReviewClaimsScreen()]) {
    testWidgets('${screen.runtimeType} shows claims loading', (tester) async {
      final pending = Completer<List<ClaimRequest>>();

      await tester.pumpWidget(
        _app(screen, _Items(() async => []), _Claims(() => pending.future)),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('${screen.runtimeType} retries a claims error', (tester) async {
      final claims = _Claims(() async {
        throw const NetworkException('Offline');
      });

      await tester.pumpWidget(_app(screen, _Items(() async => []), claims));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorRetryView), findsOneWidget);

      claims.load = () async => [];
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorRetryView), findsNothing);
    });
  }
}
