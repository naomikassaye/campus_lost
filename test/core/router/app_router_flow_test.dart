import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: unused_import
import 'package:campus_lost/features/profile/presentation/profile_screen.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/core/router/app_router.dart';
import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/auth/presentation/login_screen.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/item_details/presentation/item_details_screen.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

void main() {
  testWidgets('sign-in returns the user to the page they asked for', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CampusLostApp()));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    final container = _container(tester);
    final router = container.read(routerProvider);
    final destination = AppRoutes.itemDetails('item-2');

    router.go(destination);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    expect(
      router.routerDelegate.currentConfiguration.uri.queryParameters['from'],
      destination,
    );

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

    expect(find.byType(ItemDetailsScreen), findsOneWidget);

    expect(router.routerDelegate.currentConfiguration.uri.path, destination);

    expect(identical(router, container.read(routerProvider)), isTrue);
  });

  testWidgets('signing out sends the user back to sign-in', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CampusLostApp()));
    await tester.pumpAndSettle();

    final container = _container(tester);

    final signedIn = await container
        .read(authControllerProvider.notifier)
        .signIn(email: 'student@aau.edu.et', password: 'password123');

    expect(signedIn, isTrue);

    await tester.pumpAndSettle();

    expect(find.byType(FeedScreen), findsOneWidget);

    await container.read(authControllerProvider.notifier).signOut();

    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(container.read(currentUserProvider), isNull);
  });
  testWidgets('student starts on feed after custodian signs out from profile', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CampusLostApp()));
    await tester.pumpAndSettle();

    final container = _container(tester);
    final router = container.read(routerProvider);
    final auth = container.read(authControllerProvider.notifier);

    final custodianSignedIn = await auth.signIn(
      email: 'custodian@aau.edu.et',
      password: 'password123',
    );

    expect(custodianSignedIn, isTrue);
    await tester.pumpAndSettle();

    expect(find.byType(FeedScreen), findsOneWidget);
    expect(container.read(currentUserProvider)?.isCustodian, isTrue);

    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);

    await auth.signOut();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(container.read(currentUserProvider), isNull);

    final studentSignedIn = await auth.signIn(
      email: 'student@aau.edu.et',
      password: 'password123',
    );

    expect(studentSignedIn, isTrue);
    await tester.pumpAndSettle();

    expect(container.read(currentUserProvider)?.isCustodian, isFalse);
    expect(router.routerDelegate.currentConfiguration.uri.path, AppRoutes.feed);
    expect(find.byType(FeedScreen), findsOneWidget);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(identical(router, container.read(routerProvider)), isTrue);
  });
}
