import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/core/widgets/app_shell.dart';
import 'package:campus_lost/core/widgets/placeholder_page.dart';
import 'package:campus_lost/core/widgets/splash_screen.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/login_screen.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/auth/presentation/verify_email_screen.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/item_details/presentation/item_details_screen.dart';
import 'package:campus_lost/features/report_item/presentation/report_item_screen.dart';
import 'package:campus_lost/features/claim/presentation/claim_form_screen.dart';
import 'package:campus_lost/features/my_activity/presentation/my_activity_screen.dart';
import 'package:campus_lost/features/profile/presentation/profile_screen.dart';
import 'package:campus_lost/features/review_claims/presentation/review_claims_screen.dart';

/// Determines the destination from the authentication state and
/// requested address. Returns null when no redirect is needed.
String? authRedirect({
  required AuthUser? user,
  required bool isRestoring,
  required Uri uri,
}) {
  final path = uri.path;
  final onSplash = path == AppRoutes.splash;
  final onLogin = path == AppRoutes.login;
  final onVerifyEmail = path == AppRoutes.verifyEmail;
  final from = _internalPath(uri.queryParameters['from']);

  if (isRestoring) {
    if (onSplash) return null;

    return _withFrom(
      AppRoutes.splash,
      (onLogin || onVerifyEmail) ? from : uri.toString(),
    );
  }

  if (user == null) {
    if (onLogin) return null;

    return _withFrom(
      AppRoutes.login,
      (onSplash || onVerifyEmail) ? from : uri.toString(),
    );
  }

  if (!user.isEmailVerified) {
    if (onVerifyEmail) return null;

    return _withFrom(
      AppRoutes.verifyEmail,
      (onSplash || onLogin) ? from : uri.toString(),
    );
  }

  if (onSplash || onLogin || onVerifyEmail) {
    if (from != null &&
        Uri.parse(from).path == AppRoutes.reviewClaims &&
        !user.isCustodian) {
      return AppRoutes.feed;
    }

    return from ?? AppRoutes.feed;
  }

  if (path == AppRoutes.reviewClaims && !user.isCustodian) {
    return AppRoutes.feed;
  }

  return null;
}

/// Accepts internal destinations and rejects external addresses
/// and authentication routes that could cause redirect loops.
String? _internalPath(String? value) {
  if (value == null ||
      !value.startsWith('/') ||
      value.startsWith('//') ||
      value.contains('\\')) {
    return null;
  }

  final uri = Uri.tryParse(value);

  if (uri == null || uri.hasScheme || uri.hasAuthority) {
    return null;
  }

  if (uri.path == AppRoutes.login ||
      uri.path == AppRoutes.splash ||
      uri.path == AppRoutes.verifyEmail) {
    return null;
  }

  return value;
}

String _withFrom(String base, String? target) {
  final from = _internalPath(target);

  if (from == null) return base;

  return Uri(path: base, queryParameters: {'from': from}).toString();
}

final routerProvider = Provider<GoRouter>((ref) {
  // Keep one router and refresh its redirect when auth changes.
  final refresh = ValueNotifier<int>(0);

  // Distinguish a terminated session from an initial signed-out visit.
  bool sessionEnded = false;

  ref.listen(currentUserProvider, (previous, next) {
    if (previous != null && next == null) {
      sessionEnded = true;
    } else if (next != null) {
      sessionEnded = false;
    }

    refresh.value++;
  });

  ref.listen(authRestoringProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.feed,
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = ref.read(currentUserProvider);
      final isRestoring = ref.read(authRestoringProvider);

      // Do not carry the previous user's destination into a new session.
      if (sessionEnded && user == null && !isRestoring) {
        sessionEnded = false;

        if (state.uri.toString() != AppRoutes.login) {
          return AppRoutes.login;
        }

        return null;
      }

      return authRedirect(user: user, isRestoring: isRestoring, uri: state.uri);
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.feed,
                builder: (context, state) => const FeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.report,
                builder: (context, state) => const ReportItemScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.activity,
                builder: (context, state) => const MyActivityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.itemDetailsPattern,
        builder: (context, state) =>
            ItemDetailsScreen(itemId: state.pathParameters['itemId']!),
      ),
      GoRoute(
        path: AppRoutes.claimFormPattern,
        builder: (context, state) =>
            ClaimFormScreen(itemId: state.pathParameters['itemId']!),
      ),
      GoRoute(
        path: AppRoutes.reviewClaims,
        builder: (context, state) => const ReviewClaimsScreen(),
      ),
    ],
    errorBuilder: (context, state) =>
        const PlaceholderPage(title: 'Page not found'),
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });

  return router;
});
