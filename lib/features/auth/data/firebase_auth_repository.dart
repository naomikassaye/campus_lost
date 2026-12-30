import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/domain/auth_validators.dart';

const _noConnection = 'No connection. Check your internet and try again.';
const _profileUnavailable = 'Your profile could not be loaded. Try again.';
const _incompleteAccount =
    'Your account was created, but your profile could not be saved. '
    'Please sign in again to finish setting it up.';

AuthException authExceptionFromFirebase(FirebaseAuthException e) {
  return AuthException(switch (e.code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Incorrect email or password.',
    'email-already-in-use' => 'An account with this email already exists.',
    'weak-password' => 'Please choose a stronger password.',
    'too-many-requests' =>
      'Too many requests. Please wait a moment and try again.',
    'user-token-expired' => 'Your session expired. Please sign in again.',
    'network-request-failed' => _noConnection,
    _ => 'Authentication failed. Please try again.',
  });
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({required this._auth, required this._firestore});

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Future<User>? _accountCreation;
  final Map<String, Future<AuthUser>> _loading = {};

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
      return await _signedInUser(credential.user!);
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
    final trimmedName = fullName.trim();
    if (!_isUniversityEmail(email)) throw const UniversityAccountException();
    final creation = _createAccount(
      trimmedName,
      email.trim().toLowerCase(),
      password,
    );
    _accountCreation = creation;

    try {
      final user = await creation;
      if (!user.emailVerified) {
        return AuthUser(
          id: user.uid,
          fullName: trimmedName.isNotEmpty ? trimmedName : (user.email ?? ''),
          email: user.email ?? '',
          isEmailVerified: false,
        );
      }
      return await _signedInUser(user);
    } on FirebaseAuthException catch (e) {
      throw authExceptionFromFirebase(e);
    } on FirebaseException {
      await _auth.signOut();
      throw const AuthException(_incompleteAccount);
    } finally {
      if (identical(_accountCreation, creation)) _accountCreation = null;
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

    if (fullName.isNotEmpty) {
      try {
        await user.updateDisplayName(fullName);
      } on FirebaseAuthException catch (_) {}
    }

    if (user.emailVerified) {
      await _users.doc(user.uid).set(_newProfile(fullName, email));
    }

    return user;
  }

  Map<String, dynamic> _newProfile(String fullName, String email) => {
    'fullName': fullName,
    'email': email,
    'role': 'student',
    'createdAt': Timestamp.now(),
  };

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('Please sign in first.');
    }
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw authExceptionFromFirebase(e);
    }
  }

  @override
  Future<AuthUser?> reloadUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      await user.reload();
      final refreshed = _auth.currentUser;
      if (refreshed == null) return null;
      if (refreshed.emailVerified) {
        await refreshed.getIdToken(true);
      }
      return await _signedInUser(refreshed);
    } on FirebaseAuthException catch (e) {
      throw authExceptionFromFirebase(e);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Stream<AuthUser?> authStateChanges() =>
      _auth.authStateChanges().asyncMap<AuthUser?>(
        (user) async => user == null ? null : await _signedInUser(user),
      );

  @override
  Future<AuthUser?> restoreSession() => authStateChanges().first;

  bool _isUniversityEmail(String? email) {
    final parts = (email ?? '').trim().toLowerCase().split('@');
    return parts.length == 2 &&
        parts.first.isNotEmpty &&
        parts.last == AuthValidators.allowedDomain;
  }

  // Sign-in, session restore and reload all pass through here.
  Future<AuthUser> _signedInUser(User user) async {
    if (!_isUniversityEmail(user.email)) {
      await _auth.signOut();
      throw const UniversityAccountException();
    }

    if (!user.emailVerified) {
      final email = user.email ?? '';
      final displayName = user.displayName?.trim();
      return AuthUser(
        id: user.uid,
        fullName: (displayName != null && displayName.isNotEmpty)
            ? displayName
            : email,
        email: email,
        isEmailVerified: false,
      );
    }

    try {
      return await _loadProfile(user);
    } on AuthException {
      await _auth.signOut();
      rethrow;
    }
  }

  Future<AuthUser> _loadProfile(User user) {
    final running = _loading[user.uid];
    if (running != null) return running;

    final load = _readOrRepairProfile(user);
    _loading[user.uid] = load;
    return load.whenComplete(() => _loading.remove(user.uid));
  }

  Future<AuthUser> _readOrRepairProfile(User user) async {
    try {
      await _accountCreation;
    } catch (_) {
      throw const AuthException(_incompleteAccount);
    }

    final email = user.email ?? '';
    final document = _users.doc(user.uid);

    try {
      final isCustodian = await _hasCustodianClaim(user);
      final snapshot = await document.get();

      if (!snapshot.exists) {
        final displayName = user.displayName?.trim();
        final fallbackName = (displayName != null && displayName.isNotEmpty)
            ? displayName
            : email;
        await document.set(_newProfile(fallbackName, email));
        return AuthUser(
          id: user.uid,
          fullName: fallbackName,
          email: email,
          isCustodian: isCustodian,
        );
      }

      final data = snapshot.data();
      return AuthUser(
        id: user.uid,
        fullName: data?['fullName'] as String? ?? email,
        email: email,
        isCustodian: isCustodian,
      );
    } on FirebaseException catch (e) {
      throw AuthException(
        e.code == 'unavailable' || e.code == 'network-request-failed'
            ? _noConnection
            : _profileUnavailable,
      );
    }
  }

  /// The custodian role comes only from the `custodian` custom claim, which
  /// an administrator sets. The profile document never grants privileges.
  Future<bool> _hasCustodianClaim(User user) async {
    IdTokenResult token;
    try {
      token = await user.getIdTokenResult(true);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'network-request-failed') rethrow;
      // Offline: keep using the last token issued to this device.
      token = await user.getIdTokenResult();
    }
    return token.claims?['custodian'] == true;
  }
}
