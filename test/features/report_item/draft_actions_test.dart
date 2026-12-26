import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/draft_actions.dart';

import '../../helpers/report_draft_fakes.dart';

void main() {
  testWidgets('shows a message when auto-save fails', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: draftTestOverrides,
        child: const MaterialApp(home: Scaffold(body: DraftActions())),
      ),
    );
    await tester.pumpAndSettle();

    const message = 'Auto-save failed. Tap Save Draft to try again.';
    expect(find.text(message), findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(DraftActions)),
    );
    container.read(draftSaveFailedProvider.notifier).set(true);
    await tester.pump();
    expect(find.text(message), findsOneWidget);

    container.read(draftSaveFailedProvider.notifier).set(false);
    await tester.pump();
    expect(find.text(message), findsNothing);
  });
}
