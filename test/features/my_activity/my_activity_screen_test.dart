import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/my_activity/presentation/my_activity_screen.dart';

void main() {
  testWidgets('shows the signed-in student reports and claims', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(
            const AuthUser(
              id: 'user-1',
              fullName: 'Selam Kebede',
              email: 'student@aau.edu.et',
            ),
          ),
          itemRepositoryProvider.overrideWith(
            (ref) => InMemoryItemRepository(),
          ),
          claimRepositoryProvider.overrideWith(
            (ref) => InMemoryClaimRepository(),
          ),
        ],
        child: const MaterialApp(home: MyActivityScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Black wallet'), findsOneWidget);
    expect(find.text('Phone charger'), findsOneWidget);
    expect(find.text('Set of keys'), findsOneWidget);
    expect(find.text('Scientific calculator'), findsNothing);

    expect(find.text('My reports'), findsOneWidget);
    expect(find.text('My claims'), findsOneWidget);
    expect(
      find.text('The keyring has a small silver tag with my initials.'),
      findsOneWidget,
    );
  });

  testWidgets('asks a signed-out user to sign in', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(null),
          itemRepositoryProvider.overrideWith(
            (ref) => InMemoryItemRepository(),
          ),
          claimRepositoryProvider.overrideWith(
            (ref) => InMemoryClaimRepository(),
          ),
        ],
        child: const MaterialApp(home: MyActivityScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Please sign in to see your activity.'), findsOneWidget);
  });
}
