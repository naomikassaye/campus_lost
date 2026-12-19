import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late InMemoryAuthRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = InMemoryAuthRepository();
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
  });

  void startController() {
    container.listen(authControllerProvider, (previous, next) {});
  }

  test('restores a stored session', () async {
    await repo.signIn(email: 'student@aau.edu.et', password: 'password123');

    startController();
    expect(container.read(authRestoringProvider), isTrue);

    await _settle();

    expect(container.read(authRestoringProvider), isFalse);
    expect(container.read(currentUserProvider)?.id, 'user-1');
  });

  test('with no stored session, restoring ends signed out', () async {
    startController();
    expect(container.read(authRestoringProvider), isTrue);

    await _settle();

    expect(container.read(authRestoringProvider), isFalse);
    expect(container.read(currentUserProvider), isNull);
  });

  test('follows auth changes made outside the controller', () async {
    startController();
    await _settle();

    await repo.signIn(email: 'student@aau.edu.et', password: 'password123');
    await _settle();
    expect(container.read(currentUserProvider), isNotNull);

    await repo.signOut();
    await _settle();
    expect(container.read(currentUserProvider), isNull);
  });
}