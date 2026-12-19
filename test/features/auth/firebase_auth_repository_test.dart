import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/data/firebase_auth_repository.dart';

const _email = 'student@aau.edu.et';

MockUser _mockUser() => MockUser(uid: 'u1', email: _email);

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() => firestore = FakeFirebaseFirestore());

  Future<void> storeProfile(String role) =>
      firestore.collection('users').doc('u1').set({
        'fullName': 'Selam Kebede',
        'email': _email,
        'role': role,
      });

  group('authExceptionFromFirebase', () {
    String message(String code) =>
        authExceptionFromFirebase(FirebaseAuthException(code: code)).message;

    test('wrong password, unknown account and invalid credential match', () {
      final shared = message('invalid-credential');

      expect(shared, 'Incorrect email or password.');
      expect(message('wrong-password'), shared);
      expect(message('user-not-found'), shared);
    });

    test('maps the other codes of the plan', () {
      expect(
        message('email-already-in-use'),
        'An account with this email already exists.',
      );
      expect(message('weak-password'), 'Please choose a stronger password.');
      expect(message('network-request-failed'), contains('No connection'));
    });

    test('an unknown code still gives a message', () {
      expect(message('something-new'), isNotEmpty);
    });
  });

  group('FirebaseAuthRepository', () {
    test('signIn reads the name and role from users/{uid}', () async {
      await storeProfile('custodian');
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(mockUser: _mockUser()),
        firestore: firestore,
      );

      final user = await repo.signIn(email: _email, password: 'password123');

      expect(user.fullName, 'Selam Kebede');
      expect(user.isCustodian, isTrue);
    });

    test('a user without a profile is a student', () async {
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(mockUser: _mockUser()),
        firestore: firestore,
      );

      final user = await repo.signIn(email: _email, password: 'password123');

      expect(user.isCustodian, isFalse);
    });

    test('register creates the student profile', () async {
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(),
        firestore: firestore,
      );

      final user = await repo.register(
        fullName: ' New Student ',
        email: 'New@aau.edu.et',
        password: 'password123',
      );

      final data = (await firestore.collection('users').get()).docs.single
          .data();
      expect(data['fullName'], 'New Student');
      expect(data['email'], 'new@aau.edu.et');
      expect(data['role'], 'student');
      expect(data['createdAt'], isNotNull);
      expect(user.fullName, 'New Student');
      expect(user.isCustodian, isFalse);
    });

    test('restoreSession returns the signed-in user', () async {
      await storeProfile('student');
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(signedIn: true, mockUser: _mockUser()),
        firestore: firestore,
      );

      expect((await repo.restoreSession())?.id, 'u1');
    });

    test('signOut ends the session', () async {
      final auth = MockFirebaseAuth(signedIn: true, mockUser: _mockUser());
      final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);

      await repo.signOut();

      expect(auth.currentUser, isNull);
    });
  });
}