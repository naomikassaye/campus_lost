import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/theme/app_theme.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/image_labelling/domain/image_labelling_service.dart';
import 'package:campus_lost/features/image_labelling/presentation/providers/image_labelling_provider.dart';
import 'package:campus_lost/features/image_labelling/presentation/widgets/category_suggestion_section.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/presentation/report_item_screen.dart';

import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';

import '../../helpers/fake_draft_image_storage.dart';
import 'fakes.dart';

void main() {
  late FakeLabeller labeller;
  late InMemoryItemRepository repository;
  late ProviderContainer container;

  setUp(() {
    labeller = FakeLabeller();
    repository = InMemoryItemRepository();
  });

  Future<void> pump(
    WidgetTester tester, {
    bool fullScreen = false,
    double width = 412,
    double textScale = 1,
    ThemeMode mode = ThemeMode.light,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 2000);
    addTearDown(tester.view.reset);

    container = ProviderContainer.test(
      overrides: [
        reportDraftLocalDataSourceProvider.overrideWithValue(
          InMemoryReportDraftStorage({}, 'u1'),
        ),
        reportDraftImageStorageProvider.overrideWithValue(
          FakeDraftImageStorage(),
        ),
        imageLabellingServiceProvider.overrideWithValue(labeller),
        imagePickerServiceProvider.overrideWithValue(FakePicker()),
        labellingTimeoutProvider.overrideWithValue(const Duration(seconds: 2)),
        itemRepositoryProvider.overrideWithValue(repository),
        currentUserProvider.overrideWithValue(
          const AuthUser(id: 'u1', fullName: 'Test', email: 't@aau.edu.et'),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: fullScreen
              ? const ReportItemScreen()
              : const Scaffold(
                  body: SingleChildScrollView(
                    padding: EdgeInsets.all(20),
                    child: CategorySuggestionSection(),
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> pick(WidgetTester tester) async {
    await container
        .read(reportItemProvider.notifier)
        .pickImage(ReportImageSource.gallery);
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pump();
  }

  testWidgets('shows nothing without a photo', (tester) async {
    await pump(tester);

    expect(find.text('Category help'), findsNothing);
  });

  testWidgets('discloses first and never calls the model without consent', (
    tester,
  ) async {
    await pump(tester);
    await pick(tester);

    expect(find.text(aiDisclosureText), findsOneWidget);
    await tap(tester, 'Not now');

    expect(labeller.requests, isEmpty);
    expect(find.textContaining('AI is off'), findsOneWidget);

    await tap(tester, 'Review AI option');
    expect(find.text(aiDisclosureText), findsOneWidget);
  });

  testWidgets('loading can be cancelled and the late answer is ignored', (
    tester,
  ) async {
    await pump(tester);
    await pick(tester);
    await tap(tester, 'Suggest category');

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tap(tester, 'Cancel');
    labeller.requests.single.complete(calculatorLabels);
    await tester.pump();

    expect(find.text('No suggestion is shown.'), findsOneWidget);
  });

  testWidgets('a suggestion can be dismissed without changing the category', (
    tester,
  ) async {
    await pump(tester);
    await pick(tester);
    await tap(tester, 'Suggest category');
    labeller.requests.single.complete(calculatorLabels);
    await tester.pump();

    expect(find.text('Suggested: Calculators'), findsOneWidget);
    expect(container.read(reportItemProvider).category, isNull);
    await tap(tester, 'Dismiss');

    expect(find.text('Suggested: Calculators'), findsNothing);
    expect(container.read(reportItemProvider).category, isNull);
  });

  testWidgets('turning AI off removes the suggestion', (tester) async {
    await pump(tester);
    await pick(tester);
    await tap(tester, 'Suggest category');
    labeller.requests.single.complete(calculatorLabels);
    await tester.pump();

    await tap(tester, 'Turn off AI');

    expect(find.text('Suggested: Calculators'), findsNothing);
    expect(find.textContaining('AI is off'), findsOneWidget);
  });

  testWidgets('no suggestion offers the manual choice', (tester) async {
    await pump(tester);
    await pick(tester);
    await tap(tester, 'Suggest category');
    labeller.requests.single.complete(const []);
    await tester.pump();

    expect(find.textContaining('No suggestion for this photo'), findsOneWidget);
  });

  testWidgets('a slow model times out and can be retried', (tester) async {
    await pump(tester);
    await pick(tester);
    await tap(tester, 'Suggest category');
    await tester.pump(const Duration(seconds: 3));

    expect(find.textContaining('took too long'), findsOneWidget);
    await tap(tester, 'Retry');
    expect(labeller.requests, hasLength(2));

    labeller.requests.last.complete(calculatorLabels);
    await tester.pump();
    expect(find.text('Suggested: Calculators'), findsOneWidget);
  });

  testWidgets('each failure has its own message', (tester) async {
    const cases = {
      LabellingFailure.unreadableImage: 'could not be read',
      LabellingFailure.unavailable: 'not available on this device',
      LabellingFailure.failed: 'analysis failed',
    };
    await pump(tester);

    for (final entry in cases.entries) {
      await pick(tester);
      await tap(tester, 'Suggest category');
      labeller.requests.last.completeError(LabellingException(entry.key));
      await tester.pump();

      expect(find.textContaining(entry.value), findsOneWidget);
    }
  });

  testWidgets('replacing the photo asks again and ignores the old answer', (
    tester,
  ) async {
    await pump(tester);
    await pick(tester);
    await tap(tester, 'Suggest category');

    await pick(tester);
    labeller.requests.single.complete(calculatorLabels);
    await tester.pump();

    expect(find.text(aiDisclosureText), findsOneWidget);
    expect(find.text('Suggested: Calculators'), findsNothing);
  });

  testWidgets('AI controls are disabled during submission', (tester) async {
    await pump(tester);
    await pick(tester);

    container.read(reportItemProvider.notifier).setSubmitting(true);
    await tester.pump();

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Suggest category'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('Use updates the visible category dropdown', (tester) async {
    await pump(tester, fullScreen: true);
    await pick(tester);
    await tap(tester, 'Suggest category');
    labeller.requests.single.complete(calculatorLabels);
    await tester.pump();

    await tap(tester, 'Use');

    final dropdown = find.byType(DropdownButtonFormField<ItemCategory>);
    expect(
      tester.state<FormFieldState<ItemCategory>>(dropdown).value,
      ItemCategory.calculators,
    );
    expect(find.textContaining('Category set to Calculators'), findsOneWidget);
    // Let the draft auto-save timer finish.
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('a report submits while the suggestion is still loading', (
    tester,
  ) async {
    await pump(tester, fullScreen: true);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Lost calculator');
    await tester.enterText(fields.at(1), 'Black calculator, blue cover.');
    await tester.enterText(fields.at(2), '4 Kilo');
    container
        .read(reportItemProvider.notifier)
        .setCategory(ItemCategory.calculators);
    await pick(tester);
    await tap(tester, 'Suggest category');

    await tester.ensureVisible(find.text('Submit Report'));
    await tester.tap(find.text('Submit Report'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect((await repository.getAll()).first.title, 'Lost calculator');

    labeller.requests.single.complete(calculatorLabels);
    await tester.pump();
    expect(find.text('Suggested: Calculators'), findsNothing);
  });

  for (final width in [360.0, 900.0]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('accessible at ${width.round()} px, ${mode.name}', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pump(tester, width: width, mode: mode, textScale: 2);
        await pick(tester);

        Future<void> check() async {
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        }

        await check();
        await tap(tester, 'Suggest category');
        labeller.requests.single.complete(calculatorLabels);
        await check();
        semantics.dispose();
      });
    }
  }
}
