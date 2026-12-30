// Story 1: register, sign in, session identity and sign out.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';

import 'support/harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('story 1: register, sign out and sign in', (tester) async {
    await startHarness();
    await pumpApp(tester);
    const email = 'newstudent@aau.edu.et';

    await tapOn(tester, find.byKey(const Key('auth-toggle-mode')));
    await typeInto(tester, find.byKey(const Key('auth-name')), 'New Student');
    await typeInto(tester, find.byKey(const Key('auth-email')), 'a@gmail.com');
    await typeInto(tester, find.byKey(const Key('auth-password')), password);
    await typeInto(tester, find.byKey(const Key('auth-confirm')), password);
    await tapOn(tester, find.byKey(const Key('auth-submit')));
    await waitFor(
      tester,
      find.text('Please use your @aau.edu.et university email.'),
    );

    await typeInto(tester, find.byKey(const Key('auth-email')), email);
    await tapOn(tester, find.byKey(const Key('auth-submit')));
    await waitFor(tester, find.text('Verify your email'));

    // Other screens stay closed until the address is verified.
    await goTo(tester, AppRoutes.feed);
    await waitFor(tester, find.text('Verify your email'));
    await tapOn(tester, find.text('I have verified my email'));
    await waitFor(tester, find.textContaining('not verified yet'));

    await verifyThroughEmailLink(email);
    await tapOn(tester, find.text('I have verified my email'));
    await waitFor(tester, find.text('No items have been reported yet.'));
    expect(containerOf(tester).read(currentUserProvider)?.email, email);
    expect(containerOf(tester).read(currentUserProvider)?.isCustodian, false);

    // A student is redirected away from the custodian screen.
    await goTo(tester, AppRoutes.reviewClaims);
    expect(find.text('Review Claims'), findsNothing);

    await goTo(tester, AppRoutes.profile);
    await tapOn(tester, find.text('Sign out'));
    await waitFor(tester, find.byKey(const Key('auth-submit')));

    await signInThroughUi(tester, email, 'wrong-password');
    await waitFor(tester, find.text('Incorrect email or password.'));

    await signInThroughUi(tester, email);
    await waitFor(tester, find.text('No items have been reported yet.'));
  });
}
