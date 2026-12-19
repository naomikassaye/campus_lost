import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campus_lost/features/auth/data/firebase_auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockFirestore extends Mock implements FirebaseFirestore {}
// ignore_for_file: subtype_of_sealed_class
class _MockUsers extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

class _MockProfile extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

const _email = 'student@aau.edu.et';

MockUser _mockUser() => MockUser(uid: 'u1', email: _email);

FirebaseFirestore _brokenFirestore({
  bool failRead = false,
  bool failWrite = false,
}) {
  final firestore = _MockFirestore();
  final users = _MockUsers();
  final profile = _MockProfile();
  final failure = FirebaseException(
    plugin: 'cloud_firestore',
    code: 'unavailable',
  );

  when(() => firestore.collection('users')).thenReturn(users);
  when(() => users.doc(any())).thenReturn(profile);
  if (failRead) {
    when(() => profile.get()).thenAnswer((_) => Future.error(failure));
  }
  if (failWrite) {
    when(() => profile.set(any())).thenAnswer((_) => Future.error(failure));
  }
  return firestore;
}

Matcher _authError(String message) =>
    throwsA(isA<AuthException>().having((e) => e.message, 'message', message));

void main() {
  late FakeFirebaseFirestore firestore;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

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

  group('sign in', () {
    test('reads the name and role from users/{uid}', () async {
      await storeProfile('custodian');
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(mockUser: _mockUser()),
        firestore: firestore,
      );

      final user = await repo.signIn(email: _email, password: 'password123');

      expect(user.fullName, 'Selam Kebede');
      expect(user.isCustodian, isTrue);
    });

    test('a wrong password gives the shared message', () {
      final auth = _MockAuth();
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'wrong-password'));
      final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);

      expect(
        repo.signIn(email: _email, password: 'nope'),
        _authError('Incorrect email or password.'),
      );
    });

    test('a missing profile is repaired as a student', () async {
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(mockUser: _mockUser()),
        firestore: firestore,
      );

      final user = await repo.signIn(email: _email, password: 'password123');

      final data = (await firestore.collection('users').doc('u1').get())
          .data()!;
      expect(data['role'], 'student');
      expect(data['email'], _email);
      expect(user.isCustodian, isFalse);
    });

    test('a profile that cannot be read fails and signs out', () async {
      final auth = MockFirebaseAuth(mockUser: _mockUser());
      final repo = FirebaseAuthRepository(
        auth: auth,
        firestore: _brokenFirestore(failRead: true),
      );

      await expectLater(
        repo.signIn(email: _email, password: 'password123'),
        _authError('No connection. Check your internet and try again.'),
      );
      expect(auth.currentUser, isNull);
    });
  });

  group('register', () {
    test('creates the student profile', () async {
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

    test('a duplicate email gives its own message', () {
      final auth = _MockAuth();
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));
      final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);

      expect(
        repo.register(
          fullName: 'Copy',
          email: _email,
          password: 'password123',
        ),
        _authError('An account with this email already exists.'),
      );
    });

    test('a failed profile write is not a successful session', () async {
      final auth = MockFirebaseAuth();
      final repo = FirebaseAuthRepository(
        auth: auth,
        firestore: _brokenFirestore(failWrite: true),
      );

      await expectLater(
        repo.register(
          fullName: 'New Student',
          email: 'new@aau.edu.et',
          password: 'password123',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            contains('profile could not be saved'),
          ),
        ),
      );
      expect(auth.currentUser, isNull);
    });
  });

  group('session', () {
    test('restoreSession returns the signed-in user', () async {
      await storeProfile('student');
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(signedIn: true, mockUser: _mockUser()),
        firestore: firestore,
      );

      expect((await repo.restoreSession())?.id, 'u1');
    });

    test('restoring with an unreadable profile is an error', () async {
      final auth = MockFirebaseAuth(signedIn: true, mockUser: _mockUser());
      final repo = FirebaseAuthRepository(
        auth: auth,
        firestore: _brokenFirestore(failRead: true),
      );

      await expectLater(
        repo.restoreSession(),
        throwsA(isA<AuthException>()),
      );
      expect(auth.currentUser, isNull);
    });

    test('signOut ends the session', () async {
      final auth = MockFirebaseAuth(signedIn: true, mockUser: _mockUser());
      final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);

      await repo.signOut();

      expect(auth.currentUser, isNull);
    });
  });
}