import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';

void main() {
  late InMemoryAuthRepository repo;

  setUp(() {
    repo = InMemoryAuthRepository();
  });

  tearDown(() async {
    await repo.dispose();
  });

  test('authStateChanges emits null, then the user, then null', () async {
    final events = <AuthUser?>[];
    final subscription = repo.authStateChanges().listen(events.add);

    try {
      await repo.signIn(email: 'student@aau.edu.et', password: 'password123');

      await repo.signOut();
      await Future<void>.delayed(Duration.zero);

      expect(events.map((user) => user?.email), [
        null,
        'student@aau.edu.et',
        null,
      ]);
    } finally {
      await subscription.cancel();
    }
  });

  test('restoreSession returns the signed-in user or null', () async {
    expect(await repo.restoreSession(), isNull);

    await repo.signIn(email: 'custodian@aau.edu.et', password: 'password123');

    expect((await repo.restoreSession())?.isCustodian, isTrue);

    await repo.signOut();

    expect(await repo.restoreSession(), isNull);
  });

  test('registration emits and stores the new user', () async {
    final events = <AuthUser?>[];
    final subscription = repo.authStateChanges().listen(events.add);

    try {
      final user = await repo.register(
        fullName: 'New Student',
        email: 'new@aau.edu.et',
        password: 'password123',
      );

      await Future<void>.delayed(Duration.zero);

      expect(events, [null, user]);
      expect(await repo.restoreSession(), user);
      expect(user.isCustodian, isFalse);
    } finally {
      await subscription.cancel();
    }
  });

  test('failed sign-in does not create a session', () async {
    final events = <AuthUser?>[];
    final subscription = repo.authStateChanges().listen(events.add);

    try {
      await expectLater(
        repo.signIn(email: 'student@aau.edu.et', password: 'wrong-password'),
        throwsA(isA<AuthException>()),
      );

      await Future<void>.delayed(Duration.zero);

      expect(await repo.restoreSession(), isNull);
      expect(events, [null]);
    } finally {
      await subscription.cancel();
    }
  });
}
