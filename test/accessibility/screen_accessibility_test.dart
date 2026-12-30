import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/theme/app_theme.dart';
import 'package:campus_lost/features/auth/domain/auth_repository.dart';
import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/login_screen.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/presentation/feed_screen.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/report_item_screen.dart';

import '../helpers/report_draft_fakes.dart';

final double _logicalWidth = const int.fromEnvironment(
  'A11Y_WIDTH',
  defaultValue: 412,
).toDouble();

class _SignedOutAuthRepository implements AuthRepository {
  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<AuthUser?> reloadUser() async => null;

  @override
  Stream<AuthUser?> authStateChanges() => Stream.value(null);

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}
}

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget screen,
  ThemeMode mode, {
  double textScale = 1.0,
  InMemoryItemRepository? itemRepository,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(_logicalWidth, 915);

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...draftTestOverrides,
        authRepositoryProvider.overrideWithValue(_SignedOutAuthRepository()),
        itemRepositoryProvider.overrideWithValue(
          itemRepository ?? InMemoryItemRepository(),
        ),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          );
        },
        home: screen,
      ),
    ),
  );

  await tester.pumpAndSettle();
  final context = tester.element(find.byWidget(screen));

  expect(MediaQuery.sizeOf(context), Size(_logicalWidth, 915));

  expect(
    MediaQuery.textScalerOf(context).scale(10),
    closeTo(10 * textScale, 0.001),
  );
}

Future<void> _withSemantics(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  final semantics = tester.ensureSemantics();

  try {
    await action();
  } finally {
    semantics.dispose();
  }
}

Future<void> _tapReachable(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();

  expect(finder.hitTestable(), findsOneWidget);

  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enterReachableText(
  WidgetTester tester,
  Finder field,
  String value,
) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();

  expect(field.hitTestable(), findsOneWidget);

  await tester.enterText(field, value);
  await tester.pumpAndSettle();

  final editable = find.descendant(
    of: field,
    matching: find.byType(EditableText),
  );

  expect(tester.widget<EditableText>(editable).controller.text, value);
}

void _expectReportSelection(
  WidgetTester tester, {
  required Finder selected,
  required Finder unselected,
}) {
  expect(selected, findsOneWidget);
  expect(unselected, findsOneWidget);

  expect(
    tester.getSemantics(selected).flagsCollection.isSelected.toBoolOrNull(),
    isTrue,
  );

  expect(
    tester.getSemantics(unselected).flagsCollection.isSelected.toBoolOrNull(),
    isFalse,
  );

  expect(
    find.descendant(
      of: selected,
      matching: find.byIcon(Icons.check_circle_outline),
    ),
    findsOneWidget,
  );

  expect(
    find.descendant(
      of: unselected,
      matching: find.byIcon(Icons.check_circle_outline),
    ),
    findsNothing,
  );
}

void main() {
  const screens = <String, Widget>{
    'Login': LoginScreen(),
    'Feed': FeedScreen(),
    'Report Item': ReportItemScreen(),
  };

  final guidelines = {
    'Android tap targets': androidTapTargetGuideline,
    'iOS tap targets': iOSTapTargetGuideline,
    'labelled tap targets': labeledTapTargetGuideline,
    'text contrast': textContrastGuideline,
  };

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final screen in screens.entries) {
      for (final guideline in guidelines.entries) {
        testWidgets(
          '${screen.key} - ${mode.name} - ${guideline.key}',
          (tester) => _withSemantics(tester, () async {
            await _pumpScreen(tester, screen.value, mode);

            expect(find.byWidget(screen.value), findsOneWidget);

            await expectLater(tester, meetsGuideline(guideline.value));
          }),
        );
      }
    }

    testWidgets(
      'Feed - ${mode.name} - active search labelled controls',
      (tester) => _withSemantics(tester, () async {
        await _pumpScreen(tester, const FeedScreen(), mode);

        await tester.enterText(find.byType(TextField), 'keys');
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.clear), findsOneWidget);
        expect(find.byTooltip('Clear search'), findsOneWidget);

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.tap(find.byTooltip('Clear search'));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.clear), findsNothing);
        expect(find.text('Black wallet'), findsOneWidget);
      }),
    );

    testWidgets(
      'Report Item - ${mode.name} - found report lower controls',
      (tester) => _withSemantics(tester, () async {
        await _pumpScreen(tester, const ReportItemScreen(), mode);

        // Tall window so no control is cut off.
        tester.view.physicalSize = Size(_logicalWidth, 1600);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Found Item'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Submit Report'));
        await tester.pumpAndSettle();

        for (final guideline in guidelines.values) {
          await expectLater(tester, meetsGuideline(guideline));
        }
      }),
    );

    testWidgets(
      'Report Item - ${mode.name} - selected state and checkmark',
      (tester) => _withSemantics(tester, () async {
        await _pumpScreen(
          tester,
          const ReportItemScreen(),
          mode,
          textScale: 2.0,
        );

        final lost = find.byKey(const ValueKey('report-type-Lost Item'));

        final found = find.byKey(const ValueKey('report-type-Found Item'));

        // Lost is selected initially.
        _expectReportSelection(tester, selected: lost, unselected: found);

        // Select Found and verify both accessibility state and icon.
        await _tapReachable(tester, find.text('Found Item'));

        _expectReportSelection(tester, selected: found, unselected: lost);

        expect(
          find.byKey(const ValueKey('handoverPointField')),
          findsOneWidget,
        );

        // Switch back to Lost.
        await _tapReachable(tester, find.text('Lost Item'));

        _expectReportSelection(tester, selected: lost, unselected: found);

        expect(find.byKey(const ValueKey('handoverPointField')), findsNothing);
      }),
    );

    for (final scale in [1.25, 1.5, 2.0]) {
      testWidgets(
        'Feed - ${mode.name} - long descriptions at ${(scale * 100).round()}%',
        (tester) async {
          const description =
              'Black backpack with a small blue front pocket, '
              'a broken zipper on the left side and several '
              'notebooks inside. Last seen near the campus library.';

          final repository = InMemoryItemRepository();

          await repository.add(
            ItemReport(
              id: 'test-backpack',
              type: ReportType.lost,
              title: 'Test backpack',
              description: description,
              category: ItemCategory.keys,
              location: '4 Kilo',
              reporterId: 'test-user',
              createdAt: DateTime(2026, 12, 22),
            ),
          );

          await _pumpScreen(
            tester,
            const FeedScreen(),
            mode,
            textScale: scale,
            itemRepository: repository,
          );

          final subtitle = find.textContaining(description);

          expect(subtitle, findsOneWidget);

          await tester.ensureVisible(subtitle);
          await tester.pumpAndSettle();

          final paragraph = tester.renderObject<RenderParagraph>(subtitle);

          expect(
            paragraph.didExceedMaxLines,
            isFalse,
            reason: 'The item description must not be truncated.',
          );

          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('Login - ${mode.name} - 200% text scaling', (tester) async {
      await _pumpScreen(tester, const LoginScreen(), mode, textScale: 2.0);

      final context = tester.element(find.byType(LoginScreen));

      expect(MediaQuery.textScalerOf(context).scale(10), 20);

      final email = find.byKey(const Key('auth-email'));
      final password = find.byKey(const Key('auth-password'));
      final submit = find.byKey(const Key('auth-submit'));

      await _enterReachableText(tester, email, 'student@aau.edu.et');

      await _enterReachableText(tester, password, 'test-password');

      // Verify the password visibility control still works.
      await _tapReachable(tester, find.byTooltip('Show password'));

      expect(tester.widget<TextField>(password).obscureText, isFalse);

      await _tapReachable(tester, find.byTooltip('Hide password'));

      expect(tester.widget<TextField>(password).obscureText, isTrue);

      // Exercise validation without calling a real backend.
      await _enterReachableText(tester, password, '');
      tester.testTextInput.hide();

      await _tapReachable(tester, submit);

      expect(find.text('Please enter your password.'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Feed - ${mode.name} - 200% text scaling', (tester) async {
      await _pumpScreen(tester, const FeedScreen(), mode, textScale: 2.0);

      final context = tester.element(find.byType(FeedScreen));

      expect(MediaQuery.textScalerOf(context).scale(10), 20);

      final search = find.byType(TextField);

      await _enterReachableText(tester, search, 'keys');

      expect(find.text('Set of keys'), findsOneWidget);

      tester.testTextInput.hide();

      await _tapReachable(tester, find.byTooltip('Clear search'));

      expect(find.byIcon(Icons.clear), findsNothing);
      expect(find.text('Black wallet'), findsOneWidget);

      final category = find.byType(DropdownButton<ItemCategory?>);

      await _tapReachable(tester, category);
      await _tapReachable(tester, find.text('Keys').last);

      expect(find.text('Set of keys'), findsOneWidget);
      expect(find.text('Black wallet'), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Report Item - ${mode.name} - 200% text scaling', (
      tester,
    ) async {
      await _pumpScreen(tester, const ReportItemScreen(), mode, textScale: 2.0);

      final context = tester.element(find.byType(ReportItemScreen));

      expect(MediaQuery.textScalerOf(context).scale(10), 20);

      await _tapReachable(tester, find.text('Found Item'));

      final fields = find.byType(TextFormField);

      expect(fields, findsNWidgets(4));

      await _enterReachableText(tester, fields.at(0), 'Scientific calculator');

      await _enterReachableText(
        tester,
        fields.at(1),
        'Black scientific calculator with a blue cover.',
      );

      await _enterReachableText(tester, fields.at(2), '4 Kilo');

      await _enterReachableText(
        tester,
        find.byKey(const ValueKey('handoverPointField')),
        'Main Security Office',
      );

      tester.testTextInput.hide();
      await tester.pumpAndSettle();

      final category = find.byType(DropdownButtonFormField<ItemCategory>);

      await _tapReachable(tester, category);

      await _tapReachable(tester, find.text('Calculators').last);

      expect(
        tester.state<FormFieldState<ItemCategory>>(category).value,
        ItemCategory.calculators,
      );

      await _tapReachable(tester, find.text('Submit Report'));

      // The fields are valid, so submission reaches photo validation.
      expect(find.text('Please correct the errors in the form.'), findsNothing);

      expect(
        find.text('Please add a photo before continuing.'),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });
  }
}
