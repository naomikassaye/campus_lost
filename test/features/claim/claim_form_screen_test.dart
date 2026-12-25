import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/presentation/claim_form_screen.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';

class _RetryClaimRepo extends InMemoryClaimRepository {
  bool failReads = true;

  @override
  Future<List<ClaimRequest>> getForUser(String userId) async {
    if (failReads) throw const NetworkException('No connection.');
    return super.getForUser(userId);
  }
}

void main() {
  testWidgets('claim form is available for a found item with held status', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => const AuthUser(
              id: 'user-2',
              fullName: 'Test Student',
              email: 'student@test.com',
            ),
          ),
          itemRepositoryProvider.overrideWith(
            (ref) => InMemoryItemRepository(),
          ),
        ],
        child: const MaterialApp(home: ClaimFormScreen(itemId: 'item-3')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Scientific calculator'), findsOneWidget);
    expect(find.text('Submit Claim'), findsOneWidget);
    expect(
      find.text('This item is no longer available to claim.'),
      findsNothing,
    );
  });

  testWidgets('shows message when user has already claimed the item', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => const AuthUser(
              id: 'user-1',
              fullName: 'Selam Kebede',
              email: 'selam@test.com',
            ),
          ),
          itemRepositoryProvider.overrideWith(
            (ref) => InMemoryItemRepository(),
          ),
        ],
        child: const MaterialApp(home: ClaimFormScreen(itemId: 'item-2')),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.text('You have already submitted a claim for this item.'),
      findsOneWidget,
    );
  });

  testWidgets('shows unavailable message for a returned item', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => const AuthUser(
              id: 'user-2',
              fullName: 'Test Student',
              email: 'student@test.com',
            ),
          ),
          itemRepositoryProvider.overrideWith(
            (ref) => InMemoryItemRepository(),
          ),
        ],
        child: const MaterialApp(home: ClaimFormScreen(itemId: 'item-5')),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.text('This item is no longer available to claim.'),
      findsOneWidget,
    );
  });

  testWidgets('shows validation message when claim form is empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => const AuthUser(
              id: 'user-2',
              fullName: 'Test Student',
              email: 'student@test.com',
            ),
          ),
          itemRepositoryProvider.overrideWith(
            (ref) => InMemoryItemRepository(),
          ),
        ],
        child: const MaterialApp(home: ClaimFormScreen(itemId: 'item-3')),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Submit Claim'));
    await tester.pump();

    expect(find.text('Please explain why this item is yours.'), findsOneWidget);
  });

  testWidgets('shows ErrorRetryView and recovers on Retry', (tester) async {
    final claimsRepo = _RetryClaimRepo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialAuthUserProvider.overrideWithValue(
            const AuthUser(
              id: 'user-2',
              fullName: 'Test Student',
              email: 'student@test.com',
            ),
          ),
          claimRepositoryProvider.overrideWithValue(claimsRepo),
        ],
        child: const MaterialApp(home: ClaimFormScreen(itemId: 'item-3')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No connection.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    claimsRepo.failReads = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Submit Claim'), findsOneWidget);
  });

  testWidgets('successfully submits a claim', (tester) async {
    final container = ProviderContainer(
      overrides: [
        currentUserProvider.overrideWith(
          (ref) => const AuthUser(
            id: 'user-2',
            fullName: 'Test Student',
            email: 'student@test.com',
          ),
        ),
        itemRepositoryProvider.overrideWith((ref) => InMemoryItemRepository()),
      ],
    );

    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const ClaimFormScreen(itemId: 'item-3'),
        ),
        GoRoute(
          path: AppRoutes.itemDetails('item-3'),
          builder: (context, state) =>
              const Scaffold(body: Text('Item Details Destination')),
        ),
      ],
    );

    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField),
      'The calculator has my name written on it.',
    );

    await tester.tap(find.text('Submit Claim'));
    await tester.pumpAndSettle();

    final claims = container.read(claimsProvider).value ?? [];

    expect(
      claims.any(
        (claim) =>
            claim.itemId == 'item-3' &&
            claim.claimantId == 'user-2' &&
            claim.message == 'The calculator has my name written on it.',
      ),
      isTrue,
    );

    expect(find.text('Claim submitted successfully.'), findsOneWidget);
  });
}
