import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/auth/data/firebase_auth_repository.dart';
import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (ref.watch(firebaseEnabledProvider)) {
    return FirebaseAuthRepository(
      auth: FirebaseAuth.instance,
      firestore: ref.watch(firestoreProvider),
    );
  }

  final repository = InMemoryAuthRepository();
  ref.onDispose(() => unawaited(repository.dispose()));
  return repository;
});

final authStateProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
  retry: (_, _) => null,
);

final initialAuthUserProvider = Provider<AuthUser?>((ref) => null);

class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.isRestoring = false,
    this.error,
  });

  final AuthUser? user;
  final bool isLoading;

  /// True while a stored session is being restored at start-up.
  /// The router shows the splash screen during restoration.
  final bool isRestoring;

  final String? error;
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final initial = ref.watch(initialAuthUserProvider);
    var isFirstEvent = true;

    ref.listen(authStateProvider, (previous, next) {
      next.when(
        data: (user) {
          final ignore = isFirstEvent && initial != null;
          isFirstEvent = false;
          if (!ignore) _onUserChanged(user);
        },
        error: (error, stackTrace) => _onAuthError(error),
        loading: () {},
      );
    });

    return AuthState(user: initial, isRestoring: initial == null);
  }

  void _onUserChanged(AuthUser? user) {
    if (state.isLoading) return;
    if (!state.isRestoring && state.user == user) return;
    state = AuthState(user: user);
  }

  void _onAuthError(Object error) {
    if (state.isLoading) return;
    state = AuthState(
      error: error is AuthException
          ? error.message
          : 'Could not restore your session. Please sign in.',
    );
  }

  Future<bool> signIn({required String email, required String password}) async {
    state = const AuthState(isLoading: true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password);
      state = AuthState(user: user);
      return true;
    } on AuthException catch (e) {
      state = AuthState(error: e.message);
      return false;
    } catch (_) {
      state = const AuthState(
        error: 'An unexpected error occurred. Please try again.',
      );
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    state = const AuthState(isLoading: true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .register(fullName: fullName, email: email, password: password);
      state = AuthState(user: user);
      return true;
    } on AuthException catch (e) {
      state = AuthState(error: e.message);
      return false;
    } catch (_) {
      state = const AuthState(
        error: 'An unexpected error occurred. Please try again.',
      );
      return false;
    }
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthState();
  }

  void clearError() {
    if (state.error != null) {
      state = AuthState(user: state.user, isRestoring: state.isRestoring);
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

final currentUserProvider = Provider<AuthUser?>(
  (ref) => ref.watch(authControllerProvider.select((state) => state.user)),
);

/// Indicates whether a stored session is being restored.
final authRestoringProvider = Provider<bool>(
  (ref) =>
      ref.watch(authControllerProvider.select((state) => state.isRestoring)),
);

enum AuthMode { signIn, register }

class AuthModeNotifier extends Notifier<AuthMode> {
  @override
  AuthMode build() => AuthMode.signIn;

  void toggle() {
    state = state == AuthMode.signIn ? AuthMode.register : AuthMode.signIn;
  }
}

final authModeProvider =
    NotifierProvider.autoDispose<AuthModeNotifier, AuthMode>(
      AuthModeNotifier.new,
    );
