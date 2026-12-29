import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/draft_actions.dart';

import '../../helpers/report_draft_fakes.dart';

class _Storage extends FakeDraftStorage {
  bool fail = false;
  int saves = 0;
  int clears = 0;

  @override
  Future<void> save({
    required String reportType,
    required String title,
    required String description,
    String? category,
    required String location,
    required String handoverPoint,
    String? imagePath,
    String? matchedItemId,
  }) async {
    if (fail) throw Exception('save failed');
    saves++;
  }

  @override
  Future<void> clear() async {
    if (fail) throw Exception('clear failed');
    clears++;
  }
}

const _autoSaveMessage = 'Auto-save failed. Tap Save Draft to try again.';

Future<ProviderContainer> _pump(WidgetTester tester, _Storage storage) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reportDraftLocalDataSourceProvider.overrideWithValue(storage),
        reportDraftImageStorageProvider.overrideWithValue(
          FakeDraftImageStorage(),
        ),
      ],
      child: const MaterialApp(home: Scaffold(body: DraftActions())),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(DraftActions)));
}

Future<void> _typeTitle(WidgetTester tester, ProviderContainer c) async {
  c.read(reportItemProvider.notifier).setTitle('Blue bag');
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _openDiscardDialog(WidgetTester tester) async {
  await tester.tap(find.text('Discard Draft'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows a message when auto-save fails', (tester) async {
    final storage = _Storage()..fail = true;
    final container = await _pump(tester, storage);
    expect(find.text(_autoSaveMessage), findsNothing);

    await _typeTitle(tester, container);
    expect(find.text(_autoSaveMessage), findsOneWidget);
  });

  testWidgets('Save Draft saves and confirms', (tester) async {
    final storage = _Storage();
    await _pump(tester, storage);

    await tester.tap(find.text('Save Draft'));
    await tester.pumpAndSettle();

    expect(storage.saves, 1);
    expect(find.text('Draft saved successfully.'), findsOneWidget);
  });

  testWidgets('Save Draft reports a failed save', (tester) async {
    final storage = _Storage()..fail = true;
    await _pump(tester, storage);

    await tester.tap(find.text('Save Draft'));
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to save draft. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('Cancel keeps the draft', (tester) async {
    final storage = _Storage();
    final container = await _pump(tester, storage);
    await _typeTitle(tester, container);

    await _openDiscardDialog(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(storage.clears, 0);
    expect(container.read(reportItemProvider).title, 'Blue bag');
  });

  testWidgets('Discard clears the draft and the form', (tester) async {
    final storage = _Storage();
    final container = await _pump(tester, storage);
    await _typeTitle(tester, container);

    await _openDiscardDialog(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await tester.pumpAndSettle();

    expect(storage.clears, 1);
    expect(container.read(reportItemProvider).title, isEmpty);
    expect(find.text('Draft discarded.'), findsOneWidget);
  });

  testWidgets('a failed discard keeps the form', (tester) async {
    final storage = _Storage();
    final container = await _pump(tester, storage);
    await _typeTitle(tester, container);
    storage.fail = true;

    await _openDiscardDialog(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await tester.pumpAndSettle();

    expect(container.read(reportItemProvider).title, 'Blue bag');
    expect(
      find.text('Unable to discard draft. Please try again.'),
      findsOneWidget,
    );
  });
}
