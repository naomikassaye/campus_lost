import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/app.dart';
import 'package:campus_lost/core/router/app_router.dart';
import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/core/theme/app_theme.dart';
import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/auth/presentation/verify_email_screen.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/profile/data/in_memory_cache_maintenance.dart';
import 'package:campus_lost/features/profile/presentation/providers/profile_providers.dart';

const _unverified = AuthUser(
  id: 'u1',
  fullName: 'New Student',
  email: 'new@aau.edu.et',
  isEmailVerified: false,
);

void main() {
  String? redirect(String location, AuthUser? user) =>
      authRedirect(user: user, isRestoring: false, uri: Uri.parse(location));

  test('an unverified user is kept on the verification screen', () {
    for (final location in [
      AppRoutes.feed,
      AppRoutes.report,
      AppRoutes.reviewClaims,
      AppRoutes.login,
    ]) {
      expect(
        Uri.parse(redirect(location, _unverified)!).path,
        AppRoutes.verifyEmail,
        reason: location,
      );
    }
    expect(redirect(AppRoutes.verifyEmail, _unverified), isNull);
  });

  test('a verified user leaves the verification screen', () {
    final verified = _unverified.copyWith(isEmailVerified: true);

    expect(redirect(AppRoutes.verifyEmail, verified), AppRoutes.feed);
  });

  testWidgets('register, check, resend, verify and continue', (tester) async {
    final auth = InMemoryAuthRepository(verifyOnRegister: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          itemRepositoryProvider.overrideWithValue(InMemoryItemRepository()),
          cacheMaintenanceProvider.overrideWithValue(
            InMemoryCacheMaintenance(),
          ),
        ],
        child: const CampusLostApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await container
        .read(authControllerProvider.notifier)
        .register(
          fullName: 'New Student',
          email: 'new@aau.edu.et',
          password: 'password123',
        );
    await tester.pumpAndSettle();
    expect(find.byType(VerifyEmailScreen), findsOneWidget);

    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('I have verified my email');
    expect(find.textContaining('not verified yet'), findsOneWidget);

    await tap('Resend verification email');
    expect(auth.verificationEmailsSent, 1);
    expect(find.textContaining('Verification email sent'), findsOneWidget);

    auth.markVerified('new@aau.edu.et');
    await tap('I have verified my email');
    expect(find.byType(FeedScreen), findsOneWidget);
  });

  for (final width in [360.0, 900.0]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('accessible at ${width.round()}dp ${mode.name} 200%', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 1600);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              initialAuthUserProvider.overrideWithValue(_unverified),
              authRepositoryProvider.overrideWithValue(
                InMemoryAuthRepository(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: mode,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: const VerifyEmailScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  }
}
