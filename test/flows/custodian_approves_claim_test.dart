import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/core/router/app_router.dart';
import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';

void main() {
  testWidgets('custodian signs in, approves a claim, item becomes claimed', (
    tester,
  ) async {
    final items = InMemoryItemRepository();
    final claims = InMemoryClaimRepository(itemRepository: items);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(InMemoryAuthRepository()),
          claimRepositoryProvider.overrideWithValue(claims),
          itemRepositoryProvider.overrideWithValue(items),
        ],
        child: const CampusLostApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('auth-email')),
      'custodian@aau.edu.et',
    );
    await tester.enterText(
      find.byKey(const Key('auth-password')),
      'password123',
    );
    await tester.ensureVisible(find.byKey(const Key('auth-submit')));
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();

    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(routerProvider)
        .go(AppRoutes.reviewClaims);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('approve-claim-1')));
    await tester.pumpAndSettle();

    expect((await items.getById('item-2'))!.status, ItemStatus.claimed);

    final claim = (await claims.getAll()).firstWhere((c) => c.id == 'claim-1');
    expect(claim.status, ClaimStatus.approved);
  });
}
