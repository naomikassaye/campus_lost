// Stories 6 and 7: private claim, receipt, approval and return.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/claim/data/firestore_claim_repository.dart';

import 'support/harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('stories 6 and 7: claim to returned item', (tester) async {
    await startHarness();
    await createUser('finder@aau.edu.et', 'Finder');
    await createUser('seeker@aau.edu.et', 'Seeker');
    await createUser('other@aau.edu.et', 'Other');
    await createUser('guard@aau.edu.et', 'Guard', custodian: true);
    final item = await seedItem('finder@aau.edu.et', title: 'Blue keyring');

    // Seeker submits and tracks a claim.
    await pumpApp(tester);
    await signInThroughUi(tester, 'seeker@aau.edu.et');
    await waitFor(tester, find.text('Blue keyring'));
    await goTo(tester, AppRoutes.claimForm(item.id));
    await waitFor(tester, find.text('Submit Claim'));
    await typeInto(tester, find.byType(TextFormField), 'Red dot on one key.');
    await tapOn(tester, find.text('Submit Claim'));
    await waitFor(tester, find.text('Claim submitted successfully.'));
    await goTo(tester, AppRoutes.activity);
    await waitFor(tester, find.text('Red dot on one key.'));
    expect(find.text('pending'), findsOneWidget);

    // Another student cannot read the proof.
    await FirebaseAuth.instance.signOut();
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: 'other@aau.edu.et',
      password: password,
    );
    await expectLater(
      FirestoreClaimRepository(FirebaseFirestore.instance).getForItem(item.id),
      throwsA(isA<PermissionException>()),
    );
    await FirebaseAuth.instance.signOut();

    // Custodian confirms receipt, approves and marks returned.
    await pumpApp(tester);
    await signInThroughUi(tester, 'guard@aau.edu.et');
    await waitFor(tester, find.text('Blue keyring'));
    await goTo(tester, AppRoutes.reviewClaims);
    await waitFor(tester, find.textContaining('Confirm receipt under'));
    await tapOn(tester, find.text('Receipts'));
    await tapOn(tester, find.byKey(Key('receipt-${item.id}')));
    await waitFor(tester, find.text('No items awaiting receipt.'));
    await tapOn(tester, find.text('Claims'));
    final approve = find.widgetWithText(FilledButton, 'Approve');
    await tapOn(tester, approve);
    await waitFor(tester, find.text('No pending claims.'));
    await tapOn(tester, find.text('Approved'));
    await tapOn(tester, find.text('Mark item returned'));
    await waitFor(tester, find.text('Item status: returned'));

    final stored = await FirebaseFirestore.instance
        .doc('items/${item.id}')
        .get(const GetOptions(source: Source.server));
    expect(stored.data()?['status'], 'returned');
  });
}
