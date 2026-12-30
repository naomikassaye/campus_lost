import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/widgets/error_retry_view.dart';
import 'package:campus_lost/core/widgets/loading_view.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/login_screen.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/presentation/claim_form_screen.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/item_details/presentation/item_details_screen.dart';
import 'package:campus_lost/features/my_activity/presentation/my_activity_screen.dart';
import 'package:campus_lost/features/review_claims/presentation/review_claims_screen.dart';

const _student = AuthUser(
  id: 'user-2',
  fullName: 'Test Student',
  email: 'student@aau.edu.et',
);

class _Auth implements AuthRepository {
  final response = Completer<AuthUser>();

  @override
  Stream<AuthUser?> authStateChanges() => Stream.value(null);

  @override
  Future<AuthUser> signIn({required String email, required String password}) =>
      response.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Items extends InMemoryItemRepository {
  _Items(this.load);

  Future<List<ItemReport>> Function() load;

  @override
  Future<List<ItemReport>> getAll() => load();
}

class _FailingAdd extends InMemoryClaimRepository {
  @override
  Future<ClaimRequest> add(ClaimRequest claim) async =>
      throw const NetworkException('No connection.');
}

Widget _app(Widget screen, AuthUser user, {_Items? items}) => ProviderScope(
  overrides: [
    currentUserProvider.overrideWithValue(user),
    itemRepositoryProvider.overrideWithValue(items ?? InMemoryItemRepository()),
    claimRepositoryProvider.overrideWithValue(InMemoryClaimRepository()),
  ],
  child: MaterialApp(home: screen),
);

void main() {
  group('Login', () {
    Future<_Auth> submit(WidgetTester tester) async {
      final auth = _Auth();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(auth)],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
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
      await tester.pump();
      return auth;
    }

    testWidgets('disables submit while signing in', (tester) async {
      await submit(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('auth-submit')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('shows a sign-in failure and allows retry', (tester) async {
      final auth = await submit(tester);

      auth.response.completeError(
        const AuthException('Incorrect email or password.'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Incorrect email or password.'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('auth-submit')),
      );
      expect(button.onPressed, isNotNull);
    });
  });

  group('Claim form', () {
    const screen = ClaimFormScreen(itemId: 'item-3');

    testWidgets('loading', (tester) async {
      final pending = Completer<List<ItemReport>>();

      await tester.pumpWidget(
        _app(screen, _student, items: _Items(() => pending.future)),
      );
      await tester.pump();

      expect(find.byType(LoadingView), findsOneWidget);
    });

    testWidgets('error and retry', (tester) async {
      final items = _Items(() async => throw const NetworkException('Offline'));
      await tester.pumpWidget(_app(screen, _student, items: items));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorRetryView), findsOneWidget);

      items.load = () async => [];
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Item not found.'), findsOneWidget);
    });

    testWidgets('empty', (tester) async {
      await tester.pumpWidget(
        _app(screen, _student, items: _Items(() async => [])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Item not found.'), findsOneWidget);
    });

    testWidgets('data', (tester) async {
      await tester.pumpWidget(_app(screen, _student));
      await tester.pumpAndSettle();

      expect(find.text('Submit Claim'), findsOneWidget);
    });

    testWidgets('a failed submit keeps the text', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWithValue(_student),
            itemRepositoryProvider.overrideWithValue(InMemoryItemRepository()),
            claimRepositoryProvider.overrideWithValue(_FailingAdd()),
          ],
          child: const MaterialApp(home: screen),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'My initials.');
      await tester.tap(find.text('Submit Claim'));
      await tester.pumpAndSettle();

      expect(find.text('No connection.'), findsOneWidget);
      expect(find.text('My initials.'), findsOneWidget);
      expect(find.text('Claim submitted successfully.'), findsNothing);
    });
  });

  group('Data state', () {
    const custodian = AuthUser(
      id: 'custodian-1',
      fullName: 'Custodian',
      email: 'custodian@aau.edu.et',
      isCustodian: true,
    );
    const seededStudent = AuthUser(
      id: 'user-1',
      fullName: 'Selam Kebede',
      email: 'selam@aau.edu.et',
    );
    const cases = <String, (Widget, AuthUser, String)>{
      'Feed': (FeedScreen(), seededStudent, 'Black wallet'),
      'Item details': (
        ItemDetailsScreen(itemId: 'item-3'),
        seededStudent,
        'Scientific calculator',
      ),
      'My activity': (MyActivityScreen(), seededStudent, 'Black wallet'),
      'Review claims': (ReviewClaimsScreen(), custodian, 'Set of keys'),
    };

    for (final MapEntry(key: name, value: (screen, user, text))
        in cases.entries) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(_app(screen, user));
        await tester.pumpAndSettle();

        expect(find.text(text), findsOneWidget);
      });
    }
  });

  testWidgets('the campus filter keeps only that campus', (tester) async {
    await tester.pumpWidget(_app(const FeedScreen(), _student));
    await tester.pumpAndSettle();

    await tester.tap(find.text('All campuses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('6 Kilo').last);
    await tester.pumpAndSettle();

    expect(find.text('Scientific calculator'), findsOneWidget);
    expect(find.text('Black wallet'), findsNothing);
    expect(find.text('Set of keys'), findsNothing);
  });
}
