import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/core/theme/app_theme.dart';
import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';

import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';

import 'package:campus_lost/features/claim/data/in_memory_claim_repository.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/claim/presentation/claim_form_screen.dart';

import 'package:campus_lost/features/item_details/data/fake_place_repository.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/presentation/item_details_screen.dart';
import 'package:campus_lost/features/item_details/presentation/place_lookup_provider.dart';
import 'package:campus_lost/features/item_details/presentation/place_section.dart';

import 'package:campus_lost/features/my_activity/presentation/my_activity_screen.dart';
import 'package:campus_lost/features/review_claims/presentation/review_claims_screen.dart';

import 'package:campus_lost/features/profile/data/in_memory_cache_maintenance.dart';
import 'package:campus_lost/features/profile/presentation/profile_screen.dart';
import 'package:campus_lost/features/profile/presentation/providers/profile_providers.dart';

import 'package:campus_lost/features/image_labelling/presentation/providers/image_labelling_provider.dart';
import 'package:campus_lost/features/image_labelling/presentation/widgets/category_suggestion_section.dart';

import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/presentation/widgets/draft_actions.dart';
import 'package:campus_lost/features/auth/presentation/login_screen.dart';

import '../helpers/report_draft_fakes.dart';
import '../features/image_labelling/fakes.dart';

import 'package:campus_lost/features/claim/domain/claim_status.dart';

const student = AuthUser(
  id: 'user-1',
  fullName: 'Selam Kebede',
  email: 'student@aau.edu.et',
);

const claimant = AuthUser(
  id: 'user-2',
  fullName: 'Test Student',
  email: 'test@aau.edu.et',
);

const custodian = AuthUser(
  id: 'custodian-1',
  fullName: 'Test Custodian',
  email: 'custodian@aau.edu.et',
  isCustodian: true,
);

const campus = PlaceLocation(
  latitude: 9.03,
  longitude: 38.76,
  displayName: 'Addis Ababa University, Ethiopia',
);

Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  required double width,
  required double scale,
  required ThemeMode mode,
  required AuthUser? user,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 915);

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final items = InMemoryItemRepository();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...draftTestOverrides,
        firebaseEnabledProvider.overrideWithValue(false),
        initialAuthUserProvider.overrideWithValue(user),
        currentUserProvider.overrideWithValue(user),
        itemRepositoryProvider.overrideWithValue(items),
        claimRepositoryProvider.overrideWithValue(
          InMemoryClaimRepository(itemRepository: items),
        ),
        cacheMaintenanceProvider.overrideWithValue(InMemoryCacheMaintenance()),
        placeRepositoryProvider.overrideWithValue(
          FakePlaceRepository(result: campus),
        ),
        imageLabellingServiceProvider.overrideWithValue(FakeLabeller()),
        imagePickerServiceProvider.overrideWithValue(FakePicker()),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          );
        },
        home: screen,
      ),
    ),
  );

  await tester.pumpAndSettle();

  final context = tester.element(find.byWidget(screen));

  expect(MediaQuery.sizeOf(context), Size(width, 915));

  expect(
    MediaQuery.textScalerOf(context).scale(10),
    closeTo(10 * scale, 0.001),
  );
}

Future<void> checkGuidelines(WidgetTester tester) async {
  expect(tester.takeException(), isNull);

  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));

  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

Future<void> reachControl(WidgetTester tester, String label) async {
  final finder = find.text(label);

  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }

  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();

  expect(finder.hitTestable(), findsOneWidget);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const screens = [
    (
      'Item Details',
      ItemDetailsScreen(itemId: 'item-3'),
      claimant,
      'Claim Item',
    ),
    ('Register', LoginScreen(), null, 'Create account'),
    ('Claim Form', ClaimFormScreen(itemId: 'item-3'), claimant, 'Submit Claim'),
    ('My Activity', MyActivityScreen(), student, 'My reports'),
    ('Review Claims', ReviewClaimsScreen(), custodian, 'Set of keys'),
    ('Profile - student', ProfileScreen(), student, 'Clear cached data'),
    ('Profile - custodian', ProfileScreen(), custodian, 'Review claims'),
    (
      'Campus map',
      Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: PlaceSection(location: '4 Kilo'),
        ),
      ),
      student,
      'Find campus on map',
    ),
    (
      'AI consent',
      Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: CategorySuggestionSection(),
        ),
      ),
      student,
      'Suggest category',
    ),
    (
      'Offline draft actions',
      Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: DraftActions(),
        ),
      ),
      student,
      'Save Draft',
    ),
  ];

  for (final width in [360.0, 900.0]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final scale in [1.0, 1.25, 1.5, 2.0]) {
        for (final (name, screen, user, control) in screens) {
          testWidgets('$name - ${width.toInt()}dp - '
              '${mode.name} - ${(scale * 100).round()}%', (tester) async {
            final semantics = tester.ensureSemantics();

            try {
              await pumpScreen(
                tester,
                screen,
                width: width,
                scale: scale,
                mode: mode,
                user: user,
              );

              final container = ProviderScope.containerOf(
                tester.element(find.byWidget(screen)),
              );
              if (name == 'Register') {
                final toggle = find.byKey(const Key('auth-toggle-mode'));

                await tester.ensureVisible(toggle);
                await tester.tap(toggle);
                await tester.pumpAndSettle();

                expect(find.byKey(const Key('auth-name')), findsOneWidget);

                expect(find.byKey(const Key('auth-confirm')), findsOneWidget);

                final password = find.byKey(const Key('auth-password'));

                final confirmation = find.byKey(const Key('auth-confirm'));

                final showPassword = find.byTooltip('Show password');

                await tester.ensureVisible(showPassword);
                await tester.tap(showPassword);
                await tester.pumpAndSettle();

                expect(tester.widget<TextField>(password).obscureText, isFalse);

                expect(
                  tester.widget<TextField>(confirmation).obscureText,
                  isFalse,
                );

                final hidePassword = find.byTooltip('Hide password');

                await tester.ensureVisible(hidePassword);
                await tester.tap(hidePassword);
                await tester.pumpAndSettle();

                expect(tester.widget<TextField>(password).obscureText, isTrue);

                expect(
                  tester.widget<TextField>(confirmation).obscureText,
                  isTrue,
                );

                await reachControl(tester, 'Create account');
                await tester.tap(find.text('Create account'));
                await tester.pumpAndSettle();

                final nameField = tester.widget<TextField>(
                  find.byKey(const Key('auth-name')),
                );

                expect(nameField.decoration?.errorText, isNotNull);
              }

              if (name == 'AI consent') {
                await container
                    .read(reportItemProvider.notifier)
                    .pickImage(ReportImageSource.gallery);

                await tester.pumpAndSettle();

                expect(find.text('Category help'), findsOneWidget);
              }

              if (name == 'Offline draft actions') {
                container
                    .read(reportItemProvider.notifier)
                    .setTitle('Test calculator');

                await tester.pump(const Duration(seconds: 1));
                await tester.pumpAndSettle();
              }
              if (name == 'Review Claims' || name.startsWith('Profile')) {
                final expected = width == 360 && scale >= 1.5
                    ? Axis.vertical
                    : Axis.horizontal;

                final actual = name == 'Review Claims'
                    ? tester
                          .widget<SegmentedButton<ClaimStatus>>(
                            find.byType(SegmentedButton<ClaimStatus>),
                          )
                          .direction
                    : tester
                          .widget<SegmentedButton<ThemeMode>>(
                            find.byType(SegmentedButton<ThemeMode>),
                          )
                          .direction;

                expect(actual, expected);
              }

              await checkGuidelines(tester);
              await reachControl(tester, control);
              await checkGuidelines(tester);

              if (name == 'Campus map') {
                await tester.tap(find.text('Find campus on map'));
                await tester.pumpAndSettle();

                expect(find.text(campus.displayName), findsOneWidget);

                await checkGuidelines(tester);
              }

              if (name == 'Offline draft actions') {
                await reachControl(tester, 'Discard Draft');
                await tester.tap(find.text('Discard Draft'));
                await tester.pumpAndSettle();

                expect(find.byType(AlertDialog), findsOneWidget);

                await checkGuidelines(tester);
              }
              if (name == 'Review Claims') {
                await reachControl(tester, 'Approve');
                await tester.tap(find.text('Approve'));
                await tester.pumpAndSettle();

                await tester.pump(const Duration(seconds: 5));
                await tester.pumpAndSettle();

                await tester.tap(
                  find.descendant(
                    of: find.byType(SegmentedButton<ClaimStatus>),
                    matching: find.text('Approved'),
                  ),
                );

                await tester.pumpAndSettle();

                await reachControl(tester, 'Mark item returned');
                await checkGuidelines(tester);
              }

              if (name == 'My Activity') {
                await reachControl(tester, 'My claims');

                await reachControl(
                  tester,
                  'The keyring has a small silver tag with my initials.',
                );

                await checkGuidelines(tester);
              }

              if (name.startsWith('Profile')) {
                // Verify theme controls in their own viewport.
                final themeSelector = find.byType(SegmentedButton<ThemeMode>);

                await Scrollable.ensureVisible(
                  tester.element(themeSelector),
                  alignment: 0.5,
                );
                await tester.pumpAndSettle();

                expect(find.text('System').hitTestable(), findsOneWidget);
                expect(find.text('Light').hitTestable(), findsOneWidget);
                expect(find.text('Dark').hitTestable(), findsOneWidget);

                await checkGuidelines(tester);

                // Open and verify the cache confirmation separately.
                await reachControl(tester, 'Clear cached data');
                await tester.tap(find.text('Clear cached data'));
                await tester.pumpAndSettle();

                await Scrollable.ensureVisible(
                  tester.element(find.widgetWithText(FilledButton, 'Clear')),
                  alignment: 0.5,
                );
                await tester.pumpAndSettle();

                expect(find.text('Clear').hitTestable(), findsOneWidget);
                expect(find.text('Cancel').hitTestable(), findsOneWidget);
                // Avoid measuring a partially clipped vertical theme segment.
                final selector = tester.widget<SegmentedButton<ThemeMode>>(
                  themeSelector,
                );

                if (selector.direction == Axis.vertical) {
                  final scrollable = find.byType(Scrollable).first;
                  final position = tester
                      .state<ScrollableState>(scrollable)
                      .position;

                  final viewport = tester.getRect(scrollable);
                  final selectorRect = tester.getRect(themeSelector);
                  final segmentHeight =
                      selectorRect.height / selector.segments.length;
                  final visibleHeight = selectorRect.bottom - viewport.top;

                  if (visibleHeight > 0 && visibleHeight < segmentHeight) {
                    final target =
                        position.pixels - (segmentHeight - visibleHeight);

                    position.jumpTo(
                      target
                          .clamp(
                            position.minScrollExtent,
                            position.maxScrollExtent,
                          )
                          .toDouble(),
                    );

                    await tester.pumpAndSettle();
                  }
                }
                final reviewTile = find.widgetWithText(
                  ListTile,
                  'Review claims',
                );

                if (reviewTile.evaluate().isNotEmpty) {
                  final scrollable = find.byType(Scrollable).first;
                  final position = tester
                      .state<ScrollableState>(scrollable)
                      .position;

                  final viewport = tester.getRect(scrollable);
                  final tileRect = tester.getRect(reviewTile);
                  final visibleHeight = tileRect.bottom - viewport.top;

                  if (visibleHeight > 0 && visibleHeight < 48) {
                    position.jumpTo(
                      (position.pixels - (49 - visibleHeight))
                          .clamp(
                            position.minScrollExtent,
                            position.maxScrollExtent,
                          )
                          .toDouble(),
                    );

                    await tester.pumpAndSettle();
                  }
                }

                expect(find.text('Clear').hitTestable(), findsOneWidget);
                expect(find.text('Cancel').hitTestable(), findsOneWidget);
                await checkGuidelines(tester);

                await tester.tap(find.text('Cancel'));
                await tester.pumpAndSettle();

                await reachControl(tester, 'Sign out');

                await checkGuidelines(tester);
              }
            } finally {
              semantics.dispose();
            }
          });
        }
      }
    }
  }
}
