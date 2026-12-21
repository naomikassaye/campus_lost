import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/theme/app_theme.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/login_screen.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/presentation/report_item_screen.dart';

class _SignedOutAuthRepository implements AuthRepository {
  @override
  Stream<AuthUser?> authStateChanges() => Stream.value(null);

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}
}

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget screen,
  ThemeMode mode, {
  double textScale = 1.0,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(412, 915);

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(_SignedOutAuthRepository()),
        itemRepositoryProvider.overrideWithValue(InMemoryItemRepository()),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          );
        },
        home: screen,
      ),
    ),
  );

  await tester.pumpAndSettle();
}

Future<void> _withSemantics(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  final semantics = tester.ensureSemantics();

  try {
    await action();
  } finally {
    semantics.dispose();
  }
}

void main() {
  const screens = <String, Widget>{
    'Login': LoginScreen(),
    'Feed': FeedScreen(),
    'Report Item': ReportItemScreen(),
  };

  final guidelines = {
    'Android tap targets': androidTapTargetGuideline,
    'iOS tap targets': iOSTapTargetGuideline,
    'labelled tap targets': labeledTapTargetGuideline,
    'text contrast': textContrastGuideline,
  };

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final screen in screens.entries) {
      for (final guideline in guidelines.entries) {
        testWidgets(
          '${screen.key} - ${mode.name} - ${guideline.key}',
          (tester) => _withSemantics(tester, () async {
            await _pumpScreen(tester, screen.value, mode);

            expect(find.byWidget(screen.value), findsOneWidget);

            await expectLater(tester, meetsGuideline(guideline.value));
          }),
        );
      }
    }

    testWidgets(
      'Feed - ${mode.name} - active search labelled controls',
      (tester) => _withSemantics(tester, () async {
        await _pumpScreen(tester, const FeedScreen(), mode);

        await tester.enterText(find.byType(TextField), 'keys');
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.clear), findsOneWidget);
        expect(find.byTooltip('Clear search'), findsOneWidget);

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.tap(find.byTooltip('Clear search'));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.clear), findsNothing);
        expect(find.text('Black wallet'), findsOneWidget);
      }),
    );

    testWidgets(
      'Report Item - ${mode.name} - found report lower controls',
      (tester) => _withSemantics(tester, () async {
        await _pumpScreen(tester, const ReportItemScreen(), mode);

        await tester.tap(find.text('Found Item'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Submit Report'));
        await tester.pumpAndSettle();

        for (final guideline in guidelines.values) {
          await expectLater(tester, meetsGuideline(guideline));
        }
      }),
    );
  }

  // Check that key controls remain reachable with large text.
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final screen in screens.entries) {
      testWidgets('${screen.key} - ${mode.name} - 200% text scaling', (
        tester,
      ) async {
        await _pumpScreen(tester, screen.value, mode, textScale: 2.0);

        final context = tester.element(find.byWidget(screen.value));

        expect(MediaQuery.textScalerOf(context).scale(10), 20);

        expect(tester.takeException(), isNull);

        if (screen.key == 'Login') {
          final submit = find.byKey(const Key('auth-submit'));

          await tester.ensureVisible(submit);
          await tester.pumpAndSettle();

          expect(submit.hitTestable(), findsOneWidget);
        } else if (screen.key == 'Feed') {
          expect(find.byType(TextField), findsOneWidget);

          await tester.enterText(find.byType(TextField), 'keys');
          await tester.pumpAndSettle();

          expect(find.byTooltip('Clear search').hitTestable(), findsOneWidget);
        } else {
          await tester.ensureVisible(find.text('Found Item'));
          await tester.tap(find.text('Found Item'));
          await tester.pumpAndSettle();

          final submit = find.text('Submit Report');

          await tester.ensureVisible(submit);
          await tester.pumpAndSettle();

          expect(submit.hitTestable(), findsOneWidget);
        }

        expect(tester.takeException(), isNull);
      });
    }
  }
}
