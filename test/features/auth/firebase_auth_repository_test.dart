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

class _MockUser extends Mock implements User {}

class _MockCredential extends Mock implements UserCredential {}

class _MockToken extends Mock implements IdTokenResult {}

// ignore_for_file: subtype_of_sealed_class
class _MockUsers extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

class _MockProfile extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

const _email = 'student@aau.edu.et';

MockUser _mockUser({Map<String, dynamic>? claims}) =>
    MockUser(uid: 'u1', email: _email, customClaim: claims);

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

  Future<void> storeProfile(String role) => firestore
      .collection('users')
      .doc('u1')
      .set({'fullName': 'Selam Kebede', 'email': _email, 'role': role});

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
    Future<bool> isCustodianWith(Map<String, dynamic>? claims) async {
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(mockUser: _mockUser(claims: claims)),
        firestore: firestore,
      );
      return (await repo.signIn(
        email: _email,
        password: 'password123',
      )).isCustodian;
    }

    test('reads the name from users/{uid} and the role from claims', () async {
      await storeProfile('student');
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(
          mockUser: _mockUser(claims: {'custodian': true}),
        ),
        firestore: firestore,
      );

      final user = await repo.signIn(email: _email, password: 'password123');

      expect(user.fullName, 'Selam Kebede');
      expect(user.isCustodian, isTrue);
    });

    test('a forged profile role grants nothing without the claim', () async {
      await storeProfile('custodian');

      expect(await isCustodianWith(null), isFalse);
    });

    test('a claim that is not the boolean true grants nothing', () async {
      await storeProfile('student');

      expect(await isCustodianWith({'custodian': 'true'}), isFalse);
    });

    test('offline, the last issued token is used', () async {
      await storeProfile('student');
      final auth = _MockAuth();
      final credential = _MockCredential();
      final account = _MockUser();
      final token = _MockToken();
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);
      when(() => credential.user).thenReturn(account);
      when(() => account.uid).thenReturn('u1');
      when(() => account.email).thenReturn(_email);
      when(() => account.emailVerified).thenReturn(true);
      when(() => account.getIdTokenResult(true)).thenAnswer(
        (_) =>
            Future.error(FirebaseAuthException(code: 'network-request-failed')),
      );
      when(() => account.getIdTokenResult(false))
          .thenAnswer((_) async => token);
      when(() => token.claims).thenReturn({'custodian': true});
      final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);

      final user = await repo.signIn(email: _email, password: 'password123');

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
        repo.register(fullName: 'Copy', email: _email, password: 'password123'),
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

  group('email verification', () {
    Future<int> profiles() async =>
        (await firestore.collection('users').get()).docs.length;

    test('registering returns an unverified user without a profile', () async {
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(verifyEmailAutomatically: false),
        firestore: firestore,
      );

      final user = await repo.register(
        fullName: 'New Student',
        email: 'new@aau.edu.et',
        password: 'password123',
      );

      expect(user.isEmailVerified, isFalse);
      expect(user.fullName, 'New Student');
      expect(await profiles(), 0);
    });

    test('an unverified sign-in stays signed in and unprivileged', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(
          uid: 'u1',
          email: _email,
          isEmailVerified: false,
          customClaim: {'custodian': true},
        ),
      );
      final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);

      final user = await repo.signIn(email: _email, password: 'password123');

      expect(user.isEmailVerified, isFalse);
      expect(user.isCustodian, isFalse);
      expect(auth.currentUser, isNotNull);
      expect(await profiles(), 0);
    });

    test('reload creates the profile once the email is verified', () async {
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(
            uid: 'u1',
            email: _email,
            displayName: 'Selam Kebede',
          ),
        ),
        firestore: firestore,
      );

      final user = await repo.reloadUser();

      expect(user?.isEmailVerified, isTrue);
      expect(user?.fullName, 'Selam Kebede');
      expect(await profiles(), 1);
    });

    test('reload keeps an unverified user unverified', () async {
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'u1', email: _email, isEmailVerified: false),
        ),
        firestore: firestore,
      );

      expect((await repo.reloadUser())?.isEmailVerified, isFalse);
    });

    test('too many requests has its own message', () {
      expect(
        authExceptionFromFirebase(
          FirebaseAuthException(code: 'too-many-requests'),
        ).message,
        contains('Too many requests'),
      );
    });

    test('resending while signed out fails', () async {
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(),
        firestore: firestore,
      );

      await expectLater(
        repo.sendEmailVerification(),
        throwsA(isA<AuthException>()),
      );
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

      await expectLater(repo.restoreSession(), throwsA(isA<AuthException>()));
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
