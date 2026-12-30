import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';

/// Shown to a signed-in user whose university email is not verified yet.
/// The router leaves this screen once verification is confirmed.
class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authControllerProvider.notifier).signOut();
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not sign out. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    final theme = Theme.of(context);
    final email = auth.user?.email ?? 'your university address';
    final error = auth.error;
    final notice = auth.notice;

    return Scaffold(
      appBar: AppBar(title: const Text('Verify your email')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'CampusLost needs to confirm that you own $email.',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Open the verification link in your inbox, then come back '
                    'and tap I have verified my email. Check the spam folder '
                    'too.',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Registered before verification was required, or no email '
                    'arrived? Tap Resend verification email.',
                  ),
                  if (notice != null) ...[
                    const SizedBox(height: 16),
                    Semantics(liveRegion: true, child: Text(notice)),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        error,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                  if (auth.isLoading) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(
                      semanticsLabel: 'Please wait',
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: auth.isLoading
                        ? null
                        : controller.refreshEmailVerification,
                    child: const Text('I have verified my email'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: auth.isLoading
                        ? null
                        : controller.sendEmailVerification,
                    child: const Text('Resend verification email'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: auth.isLoading
                        ? null
                        : () => _signOut(context, ref),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
