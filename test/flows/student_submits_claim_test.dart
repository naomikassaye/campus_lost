import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/core/router/app_router.dart';
import 'package:campus_lost/core/router/app_routes.dart';

void main() {
  testWidgets('student opens an item, submits a claim, sees it in Activity', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CampusLostApp()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('auth-email')),
      'student@aau.edu.et',
    );
    await tester.enterText(
      find.byKey(const Key('auth-password')),
      'password123',
    );
    await tester.ensureVisible(find.byKey(const Key('auth-submit')));
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();

    final router = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(routerProvider);

    router.go(AppRoutes.itemDetails('item-3'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Claim Item'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField),
      'My name is engraved on the back.',
    );
    await tester.tap(find.text('Submit Claim'));
    await tester.pumpAndSettle();

    router.go(AppRoutes.activity);
    await tester.pumpAndSettle();

    expect(find.text('My name is engraved on the back.'), findsOneWidget);
  });
}
