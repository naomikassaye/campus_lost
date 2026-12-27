import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/data/local/pending_submission_store.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

import '../../helpers/report_draft_fakes.dart';

class _Items extends InMemoryItemRepository {
  final ids = <String>[];
  bool fail = true;

  @override
  Future<ItemReport> add(ItemReport item) async {
    ids.add(item.id);
    if (fail) throw Exception('offline');
    return super.add(item);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a retry after a restart reuses the same report ID', () async {
    SharedPreferences.setMockInitialValues({});
    final items = _Items();

    // Each call acts like a fresh app start.
    Future<void> submit() async {
      final container = ProviderContainer.test(
        overrides: [
          ...draftTestOverrides,
          currentUserProvider.overrideWithValue(
            const AuthUser(
              id: 'user-1',
              fullName: 'Student',
              email: 'student@aau.edu.et',
            ),
          ),
          itemRepositoryProvider.overrideWithValue(items),
          pendingSubmissionStoreProvider.overrideWithValue(
            SharedPreferencesPendingSubmissionStore(),
          ),
        ],
      );
      container.listen(reportItemProvider, (_, _) {});

      final notifier = container.read(reportItemProvider.notifier);
      notifier.setTitle('Lost calculator');
      notifier.setDescription('Black with a blue cover.');
      notifier.setCategory(ItemCategory.values.first);
      notifier.setLocation('4 Kilo');
      await notifier.submitReport();
      container.dispose();
    }

    await submit();
    items.fail = false;
    await submit();

    expect(items.ids, hasLength(2));
    expect(items.ids.last, items.ids.first);
    expect(
      await SharedPreferencesPendingSubmissionStore().load('user-1'),
      isNull,
    );
  });
}
