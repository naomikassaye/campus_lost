import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';

AuthException authExceptionFromFirebase(FirebaseAuthException e) {
  return AuthException(switch (e.code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Incorrect email or password.',
    'email-already-in-use' => 'An account with this email already exists.',
    'weak-password' => 'Please choose a stronger password.',
    'network-request-failed' =>
      'No connection. Check your internet and try again.',
    _ => 'Authentication failed. Please try again.',
  });
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
  required this._auth,
  required this._firestore,
});

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;


  Future<void>? _accountCreation;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await _toAuthUser(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw authExceptionFromFirebase(e);
    }
  }

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final creation = _createAccount(
      fullName.trim(),
      email.trim().toLowerCase(),
      password,
    );
    _accountCreation = creation;

    try {
      return await _toAuthUser(await creation);
    } on FirebaseAuthException catch (e) {
      throw authExceptionFromFirebase(e);
    } on FirebaseException {
      throw const AuthException(
        'Your account was created, but your profile could not be saved. '
        'Please sign in again.',
      );
    }
  }

  Future<User> _createAccount(
    String fullName,
    String email,
    String password,
  ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;

    await _users.doc(user.uid).set({
      'fullName': fullName,
      'email': email,
      'role': 'student',
      'createdAt': Timestamp.now(),
    });

    return user;
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Stream<AuthUser?> authStateChanges() async* {
    await for (final user in _auth.authStateChanges()) {
      yield user == null ? null : await _toAuthUser(user);
    }
  }

  @override
  Future<AuthUser?> restoreSession() => authStateChanges().first;

  Future<AuthUser> _toAuthUser(User user) async {
    try {
      await _accountCreation;
    } catch (_) {}

    Map<String, dynamic>? data;
    try {
      data = (await _users.doc(user.uid).get()).data();
    } on FirebaseException {
      data = null;
    }

    final email = user.email ?? '';
    return AuthUser(
      id: user.uid,
      fullName: data?['fullName'] as String? ?? email,
      email: email,
      isCustodian: data?['role'] == 'custodian',
    );
  }
}