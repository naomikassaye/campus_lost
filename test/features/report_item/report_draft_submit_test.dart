import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/presentation/report_item_screen.dart';

import '../../helpers/report_draft_fakes.dart';

class _Storage extends FakeDraftStorage {
  String? savedTitle;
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
    savedTitle = title;
  }

  @override
  Future<void> clear() async {
    clears++;
  }
}

class _FailingItems extends InMemoryItemRepository {
  @override
  Future<ItemReport> add(ItemReport item) async {
    throw Exception('offline');
  }
}

void main() {
  testWidgets('a failed submit keeps the draft and the form', (tester) async {
    final storage = _Storage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(
            const AuthUser(
              id: 'user-1',
              fullName: 'Student',
              email: 'student@aau.edu.et',
            ),
          ),
          itemRepositoryProvider.overrideWithValue(_FailingItems()),
          reportDraftLocalDataSourceProvider.overrideWithValue(storage),
          reportDraftImageStorageProvider.overrideWithValue(
            FakeDraftImageStorage(),
          ),
        ],
        child: const MaterialApp(home: ReportItemScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    final values = ['Lost calculator', 'Black with a blue cover.', '4 Kilo'];
    for (var i = 0; i < values.length; i++) {
      await tester.ensureVisible(fields.at(i));
      await tester.enterText(fields.at(i), values[i]);
    }
    tester.testTextInput.hide();
    await tester.pumpAndSettle();

    final category = find.byType(DropdownButtonFormField<ItemCategory>);
    await tester.ensureVisible(category);
    await tester.pumpAndSettle();
    await tester.tap(category);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculators').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Submit Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Report'));
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to submit your report. Please try again.'),
      findsOneWidget,
    );
    expect(storage.clears, 0);
    expect(storage.savedTitle, 'Lost calculator');
    expect(find.text('Lost calculator'), findsOneWidget);
  });
}
