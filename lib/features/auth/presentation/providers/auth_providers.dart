import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/auth/data/firebase_auth_repository.dart';
import 'package:campus_lost/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/feed/data/cached_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/profile/presentation/providers/profile_providers.dart';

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
    this.notice,
  });

  final AuthUser? user;
  final bool isLoading;
  final bool isRestoring;
  final String? error;
  final String? notice;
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

  /// Removes data cached by an earlier session of a rejected account.
  Future<void> _clearRejectedAccountData() async {
    try {
      await ref.read(cacheMaintenanceProvider).clear();
    } catch (error) {
      debugPrint('Cache clearing failed: $error');
    }
  }

  void _onAuthError(Object error) {
    if (state.isLoading) return;
    if (error is UniversityAccountException) {
      unawaited(_clearRejectedAccountData());
    }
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
      state = AuthState(
        user: user,
        notice: user.isEmailVerified
            ? null
            : 'Verify ${user.email} to continue. Tap Resend verification email '
                  'if you need a new link.',
      );
      return true;
    } on AuthException catch (e) {
      if (e is UniversityAccountException) await _clearRejectedAccountData();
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
      state = user.isEmailVerified
          ? AuthState(user: user)
          : await _sendFirstVerification(user);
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

  /// The account exists even if this fails, so the user stays signed in and
  /// can use Resend.
  Future<AuthState> _sendFirstVerification(AuthUser user) async {
    try {
      await ref.read(authRepositoryProvider).sendEmailVerification();
      return AuthState(
        user: user,
        notice:
            'Check ${user.email} for your verification link. If you do not '
            'see it, tap Resend verification email.',
      );
    } catch (error) {
      final reason = error is AuthException ? ' ${error.message}' : '';
      return AuthState(
        user: user,
        error:
            'Your account was created, but the verification email was not '
            'sent.$reason Tap Resend verification email.',
      );
    }
  }

  Future<bool> sendEmailVerification() async {
    final current = state.user;
    state = AuthState(user: current, isLoading: true);
    try {
      await ref.read(authRepositoryProvider).sendEmailVerification();
      state = AuthState(
        user: current,
        notice:
            'Verification email sent${current != null ? ' to ${current.email}' : ''}. '
            'Open the link in your inbox, then tap I have verified my email.',
      );
      return true;
    } on AuthException catch (e) {
      state = AuthState(user: current, error: e.message);
      return false;
    } catch (_) {
      state = AuthState(
        user: current,
        error: 'Could not send verification email. Please try again.',
      );
      return false;
    }
  }

  Future<bool> refreshEmailVerification() async {
    final current = state.user;
    state = AuthState(user: current, isLoading: true);
    try {
      final refreshed = await ref.read(authRepositoryProvider).reloadUser();
      if (refreshed == null) {
        state = const AuthState();
        return false;
      }
      if (!refreshed.isEmailVerified) {
        state = AuthState(
          user: refreshed,
          error:
              'Your email is not verified yet. Open the link in your inbox, '
              'then try again.',
        );
        return false;
      }
      state = AuthState(user: refreshed);
      return true;
    } on AuthException catch (e) {
      state = AuthState(user: current, error: e.message);
      return false;
    } catch (_) {
      state = AuthState(
        user: current,
        error: 'Could not check verification status. Please try again.',
      );
      return false;
    }
  }

  /// Signs out even if the cache cannot be cleared.
  /// Returns false when cache clearing failed.
  /// Throws if the sign-out itself fails.
  Future<bool> signOut() {
    final items = ref.read(itemRepositoryProvider);
    // No request may refill the cache until sign-out has finished.
    if (items is CachedItemRepository) {
      return items.runWithoutCaching(_clearCacheAndSignOut);
    }
    return _clearCacheAndSignOut();
  }

  Future<bool> _clearCacheAndSignOut() async {
    var cacheCleared = true;
    try {
      await ref.read(cacheMaintenanceProvider).clear();
    } catch (error) {
      cacheCleared = false;
      debugPrint('Cache clearing failed: $error');
    }
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthState();
    return cacheCleared;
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
