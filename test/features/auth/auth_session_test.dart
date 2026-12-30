import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

class _FailingRestoreRepository implements AuthRepository {
  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<AuthUser?> reloadUser() async => null;

  @override
  Stream<AuthUser?> authStateChanges() => Stream<AuthUser?>.error(
    const AuthException('Your profile could not be loaded. Try again.'),
  );

  @override
  Future<AuthUser?> restoreSession() => throw UnimplementedError();

  @override
  Future<AuthUser> signIn({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<void> signOut() => throw UnimplementedError();
}

void main() {
  late InMemoryAuthRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = InMemoryAuthRepository();
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
  });

  void startController(ProviderContainer c) {
    c.listen(authControllerProvider, (previous, next) {});
  }

  test('restores a stored session', () async {
    await repo.signIn(email: 'student@aau.edu.et', password: 'password123');

    startController(container);
    expect(container.read(authRestoringProvider), isTrue);

    await _settle();

    expect(container.read(authRestoringProvider), isFalse);
    expect(container.read(currentUserProvider)?.id, 'user-1');
  });

  test('with no stored session, restoring ends signed out', () async {
    startController(container);
    expect(container.read(authRestoringProvider), isTrue);

    await _settle();

    expect(container.read(authRestoringProvider), isFalse);
    expect(container.read(currentUserProvider), isNull);
  });

  test(
    'an error while restoring ends restoring and shows the message',
    () async {
      final failing = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FailingRestoreRepository()),
        ],
        retry: (retryCount, error) => null,
      );
      startController(failing);
      expect(failing.read(authRestoringProvider), isTrue);

      await _settle();

      expect(failing.read(authRestoringProvider), isFalse);
      expect(failing.read(currentUserProvider), isNull);
      expect(
        failing.read(authControllerProvider).error,
        'Your profile could not be loaded. Try again.',
      );
    },
  );

  test('follows auth changes made outside the controller', () async {
    startController(container);
    await _settle();

    await repo.signIn(email: 'student@aau.edu.et', password: 'password123');
    await _settle();
    expect(container.read(currentUserProvider), isNotNull);

    await repo.signOut();
    await _settle();
    expect(container.read(currentUserProvider), isNull);
  });
}
