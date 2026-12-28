// Story 5: search, campus filter and the campus map over real HTTP.
// Also start: node tool/campus_rest_server/server.mjs
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('story 5: search, filter and view on the map', (tester) async {
    await startHarness();
    await createUser('finder@aau.edu.et', 'Finder');
    await createUser('seeker@aau.edu.et', 'Seeker');
    await seedItem('finder@aau.edu.et', title: 'Main campus key');
    await seedItem(
      'finder@aau.edu.et',
      title: 'Science campus key',
      location: '4 Kilo',
    );

    await pumpApp(tester);
    await signInThroughUi(tester, 'seeker@aau.edu.et');
    await waitFor(tester, find.text('Main campus key'));

    await typeInto(tester, find.byType(TextField), 'nothing like this');
    await waitFor(tester, find.text('No items match your search or filters.'));
    await tapOn(tester, find.byTooltip('Clear search'));

    await tapOn(tester, find.text('All campuses'));
    await tapOn(tester, find.text('6 Kilo').last);
    expect(find.text('Science campus key'), findsNothing);

    await tapOn(tester, find.text('Main campus key'));
    await tapOn(tester, find.text('Find campus on map'));
    await waitFor(tester, find.textContaining('[TEST] 6 Kilo'));
  });
}
