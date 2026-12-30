import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/data/firebase_auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/profile/data/in_memory_cache_maintenance.dart';
import 'package:campus_lost/features/profile/presentation/providers/profile_providers.dart';

/// A verified account outside the university.
MockUser _outsider() => MockUser(uid: 'o1', email: 'someone@gmail.com');

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() => firestore = FakeFirebaseFirestore());

  Future<bool> noProfiles() async =>
      (await firestore.collection('users').get()).docs.isEmpty;

  final rejected = throwsA(isA<UniversityAccountException>());

  test('sign-in rejects and signs out a verified outsider', () async {
    final auth = MockFirebaseAuth(mockUser: _outsider());
    final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);

    await expectLater(
      repo.signIn(email: 'someone@gmail.com', password: 'password123'),
      rejected,
    );
    expect(auth.currentUser, isNull);
    expect(await noProfiles(), isTrue);
  });

  test('session restore rejects and signs out a verified outsider', () async {
    final auth = MockFirebaseAuth(signedIn: true, mockUser: _outsider());
    final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);

    await expectLater(repo.restoreSession(), rejected);
    expect(auth.currentUser, isNull);
  });

  test('register refuses an outside address', () async {
    final auth = MockFirebaseAuth();
    final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);

    await expectLater(
      repo.register(
        fullName: 'Outsider',
        email: 'x@aau.edu.et.example.com',
        password: 'password123',
      ),
      rejected,
    );
    expect(auth.currentUser, isNull);
  });

  test('a rejected restored session clears cached data', () async {
    final cache = InMemoryCacheMaintenance();
    await cache.save('recent', 'protected data');
    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FirebaseAuthRepository(
            auth: MockFirebaseAuth(signedIn: true, mockUser: _outsider()),
            firestore: firestore,
          ),
        ),
        cacheMaintenanceProvider.overrideWithValue(cache),
      ],
    );
    container.listen(authControllerProvider, (_, _) {});
    await pumpEventQueue();

    expect(container.read(currentUserProvider), isNull);
    expect(container.read(authControllerProvider).error, isNotNull);
    expect(await cache.read('recent'), isNull);
  });
}
