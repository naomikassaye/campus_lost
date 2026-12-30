import 'package:campus_lost/features/auth/domain/auth_user.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException: $message';
}

/// A signed-in account outside the university domain. The repository has
/// already signed it out; locally cached data must be cleared too.
class UniversityAccountException extends AuthException {
  const UniversityAccountException()
    : super('Only @aau.edu.et university accounts can use CampusLost.');
}

abstract interface class AuthRepository {
  Future<AuthUser> signIn({required String email, required String password});

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> sendEmailVerification();

  Future<AuthUser?> reloadUser();

  Future<void> signOut();

  /// Emits the current user and subsequent authentication changes.
  Stream<AuthUser?> authStateChanges();

  /// Returns the user of an existing session, if any.
  Future<AuthUser?> restoreSession();
}
