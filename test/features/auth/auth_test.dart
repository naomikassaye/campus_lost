import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/domain/auth_validators.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/profile/domain/cache_maintenance.dart';
import 'package:campus_lost/features/profile/presentation/providers/profile_providers.dart';

class _ThrowingRepository implements AuthRepository {
  @override
  Stream<AuthUser?> authStateChanges() => Stream<AuthUser?>.value(null);

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async => throw StateError('boom');

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async => throw StateError('boom');

  @override
  Future<void> signOut() async {}
}

class _FakeCacheMaintenance implements CacheMaintenance {
  bool clearCalled = false;
  bool shouldFail = false;

  @override
  Future<void> save(String key, String value) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> clear() async {
    clearCalled = true;
    if (shouldFail) {
      throw Exception('Cache clearing failed');
    }
  }
}

void main() {
  group('AuthValidators', () {
    test('email accepts @aau.edu.et and rejects invalid or other domains', () {
      expect(AuthValidators.email('student@aau.edu.et'), isNull);
      expect(AuthValidators.email('Student@AAU.EDU.ET'), isNull);
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('not-an-email'), isNotNull);
      expect(
        AuthValidators.email('student@gmail.com'),
        'Please use your @aau.edu.et university email.',
      );
      expect(
        AuthValidators.email('student@not-aau.edu.et'),
        'Please use your @aau.edu.et university email.',
      );
    });

    test('password enforces 8-char length only when checkLength is true', () {
      expect(AuthValidators.password(''), isNotNull);
      expect(AuthValidators.password('short'), isNotNull);
      expect(AuthValidators.password('short', checkLength: false), isNull);
      expect(AuthValidators.password('longenough1'), isNull);
    });

    test('fullName and confirmPassword enforce rules', () {
      expect(AuthValidators.fullName('A'), isNotNull);
      expect(AuthValidators.fullName('Ab'), isNull);
      expect(AuthValidators.confirmPassword('abc', 'abcd'), isNotNull);
      expect(AuthValidators.confirmPassword('abcd', 'abcd'), isNull);
    });
  });

  group('InMemoryAuthRepository', () {
    test('register creates a non-custodian that can sign in', () async {
      final repository = InMemoryAuthRepository();

      final created = await repository.register(
        fullName: 'New Student',
        email: 'new@aau.edu.et',
        password: 'password123',
      );
      final signedIn = await repository.signIn(
        email: 'new@aau.edu.et',
        password: 'password123',
      );

      expect(created.isCustodian, isFalse);
      expect(signedIn.id, created.id);

      await repository.dispose();
    });

    test('register rejects a duplicate email', () {
      final repository = InMemoryAuthRepository();

      expect(
        repository.register(
          fullName: 'Copy',
          email: 'student@aau.edu.et',
          password: 'password123',
        ),
        throwsA(isA<AuthException>()),
      );

      addTearDown(repository.dispose);
    });
  });

  group('AuthController', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWith(
            (ref) => InMemoryAuthRepository(),
          ),
        ],
      );
    });

    test('signIn exposes student and custodian users', () async {
      final controller = container.read(authControllerProvider.notifier);

      final studentOk = await controller.signIn(
        email: '  Student@AAU.edu.et ',
        password: 'password123',
      );

      expect(studentOk, isTrue);
      expect(container.read(currentUserProvider)?.id, 'user-1');
      expect(container.read(currentUserProvider)?.isCustodian, isFalse);

      await controller.signIn(
        email: 'custodian@aau.edu.et',
        password: 'password123',
      );

      expect(container.read(currentUserProvider)?.isCustodian, isTrue);
    });

    test('failed signIn sets an error and leaves no current user', () async {
      final ok = await container
          .read(authControllerProvider.notifier)
          .signIn(email: 'student@aau.edu.et', password: 'nope');

      expect(ok, isFalse);
      expect(container.read(currentUserProvider), isNull);
      expect(container.read(authControllerProvider).error, isNotNull);
    });

    test('unexpected errors stop loading and set a generic error', () async {
      final c = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(_ThrowingRepository()),
        ],
      );

      final ok = await c
          .read(authControllerProvider.notifier)
          .signIn(email: 'student@aau.edu.et', password: 'password123');

      expect(ok, isFalse);
      expect(c.read(authControllerProvider).isLoading, isFalse);
      expect(c.read(authControllerProvider).error, isNotNull);

      c.dispose();
    });

    test('signOut clears cache before clearing the current user', () async {
      final cache = _FakeCacheMaintenance();

      final c = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWith(
            (ref) => InMemoryAuthRepository(),
          ),
          cacheMaintenanceProvider.overrideWithValue(cache),
        ],
      );

      final controller = c.read(authControllerProvider.notifier);

      await controller.signIn(
        email: 'student@aau.edu.et',
        password: 'password123',
      );

      await controller.signOut();

      expect(cache.clearCalled, isTrue);
      expect(c.read(currentUserProvider), isNull);

      c.dispose();
    });

    test('signOut does not sign out when cache clearing fails', () async {
      final cache = _FakeCacheMaintenance()..shouldFail = true;

      final c = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWith(
            (ref) => InMemoryAuthRepository(),
          ),
          cacheMaintenanceProvider.overrideWithValue(cache),
        ],
      );

      final controller = c.read(authControllerProvider.notifier);

      await controller.signIn(
        email: 'student@aau.edu.et',
        password: 'password123',
      );

      await expectLater(controller.signOut(), throwsException);

      expect(cache.clearCalled, isTrue);
      expect(c.read(currentUserProvider)?.id, 'user-1');

      c.dispose();
    });
  });
}
