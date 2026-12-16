import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/router/app_router.dart';
import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';

const _student = AuthUser(
  id: 'user-1',
  fullName: 'Selam Kebede',
  email: 'student@aau.edu.et',
);

const _custodian = AuthUser(
  id: 'custodian-1',
  fullName: 'Kebede Abebe',
  email: 'custodian@aau.edu.et',
  isCustodian: true,
);

String? _redirect(String location, {AuthUser? user, bool restoring = false}) =>
    authRedirect(user: user, isRestoring: restoring, uri: Uri.parse(location));

String? _from(String? redirect) =>
    redirect == null ? null : Uri.parse(redirect).queryParameters['from'];

void main() {
  group('signed out', () {
    test('goes to sign-in and remembers the page', () {
      final result = _redirect(AppRoutes.itemDetails('item-2'));

      expect(Uri.parse(result!).path, AppRoutes.login);
      expect(_from(result), AppRoutes.itemDetails('item-2'));
    });

    test('stays on sign-in', () {
      expect(_redirect(AppRoutes.login), isNull);
    });

    test('preserves the requested query parameters', () {
      const destination = '/feed?category=keys';
      final result = _redirect(destination);

      expect(Uri.parse(result!).path, AppRoutes.login);
      expect(_from(result), destination);
    });
  });

  group('signed in', () {
    test('leaves sign-in for the feed', () {
      expect(_redirect(AppRoutes.login, user: _student), AppRoutes.feed);
    });

    test('goes to the remembered page after sign-in', () {
      final location = Uri(
        path: AppRoutes.login,
        queryParameters: {'from': AppRoutes.itemDetails('item-2')},
      ).toString();

      expect(
        _redirect(location, user: _student),
        AppRoutes.itemDetails('item-2'),
      );
    });

    test('ignores a remembered address outside the app', () {
      for (final bad in [
        'https://evil.example',
        '//evil.example',
        'feed',
        r'/\evil.example',
      ]) {
        final location = Uri(
          path: AppRoutes.login,
          queryParameters: {'from': bad},
        ).toString();

        expect(
          _redirect(location, user: _student),
          AppRoutes.feed,
          reason: bad,
        );
      }
    });

    test('rejects authentication redirect loops', () {
      for (final bad in [AppRoutes.login, AppRoutes.splash]) {
        final location = Uri(
          path: AppRoutes.login,
          queryParameters: {'from': bad},
        ).toString();

        expect(
          _redirect(location, user: _student),
          AppRoutes.feed,
          reason: bad,
        );
      }
    });

    test('keeps students out of Review Claims', () {
      expect(_redirect(AppRoutes.reviewClaims, user: _student), AppRoutes.feed);
    });

    test('ignores a remembered Review Claims destination for students', () {
      final location = Uri(
        path: AppRoutes.login,
        queryParameters: {'from': AppRoutes.reviewClaims},
      ).toString();

      expect(_redirect(location, user: _student), AppRoutes.feed);
    });

    test('lets custodians into Review Claims', () {
      expect(_redirect(AppRoutes.reviewClaims, user: _custodian), isNull);
    });
  });

  group('restoring a stored session', () {
    test('shows the splash screen and remembers the page', () {
      final result = _redirect(AppRoutes.feed, restoring: true);

      expect(Uri.parse(result!).path, AppRoutes.splash);
      expect(_from(result), AppRoutes.feed);
    });

    test('stays on the splash screen', () {
      expect(_redirect(AppRoutes.splash, restoring: true), isNull);
    });

    test('leaves splash for the remembered page', () {
      final location = Uri(
        path: AppRoutes.splash,
        queryParameters: {'from': AppRoutes.activity},
      ).toString();

      expect(_redirect(location, user: _student), AppRoutes.activity);
    });

    test('leaves splash for sign-in when there is no session', () {
      final result = _redirect(AppRoutes.splash);

      expect(Uri.parse(result!).path, AppRoutes.login);
    });
  });
}
