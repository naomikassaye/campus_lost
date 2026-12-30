// Story 3: post a lost item without a photo and see it in Activity.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

import 'support/harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('story 3: report a lost item', (tester) async {
    await startHarness();
    await createUser('seeker@aau.edu.et', 'Seeker');
    await pumpApp(tester);
    await signInThroughUi(tester, 'seeker@aau.edu.et');
    await waitFor(tester, find.text('No items have been reported yet.'));
    await goTo(tester, AppRoutes.report);

    await tapOn(tester, find.text('Submit Report'));
    await waitFor(tester, find.text('Please enter the item name.'));

    Finder field(String label) => find.widgetWithText(TextFormField, label);
    await typeInto(tester, field('Item Name'), 'Lost charger');
    await typeInto(tester, field('Description'), 'White charger, long cable.');
    await typeInto(tester, field('Location'), '5 Kilo');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 300));
    await tapOn(tester, find.byType(DropdownButtonFormField<ItemCategory>));
    await tapOn(tester, find.text('Chargers').last);
    await tapOn(tester, find.text('Submit Report'));
    await waitFor(
      tester,
      find.text('Your item report has been submitted successfully.'),
    );

    await goTo(tester, AppRoutes.activity);
    await waitFor(tester, find.text('Lost charger'));
  });
}
