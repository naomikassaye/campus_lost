import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/report_item/data/local/pending_submission_store.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_state.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

import '../../helpers/report_draft_fakes.dart';

final _lost = ItemReport(
  id: 'lost-1',
  type: ReportType.lost,
  title: 'Keys',
  description: 'A set of keys',
  category: ItemCategory.keys,
  location: '4 Kilo',
  reporterId: 'owner',
  createdAt: DateTime(2026),
);

/// Opens the app's form on the saved file, like a fresh start.
(ProviderContainer, AppDatabase) _start(File file) {
  final database = AppDatabase.forFile(file);
  final container = ProviderContainer(
    overrides: [
      currentUserProvider.overrideWithValue(
        const AuthUser(
          id: 'finder',
          fullName: 'Test Student',
          email: 'student@aau.edu.et',
        ),
      ),
      reportDraftLocalDataSourceProvider.overrideWithValue(
        ReportDraftLocalDataSource(database, 'finder'),
      ),
      reportDraftImageStorageProvider.overrideWithValue(
        FakeDraftImageStorage(),
      ),
      pendingSubmissionStoreProvider.overrideWithValue(
        InMemoryPendingSubmissionStore(),
      ),
    ],
  );
  container.listen(reportItemProvider, (_, _) {});
  return (container, database);
}

Future<ReportItemState> _restored(ProviderContainer container) async {
  for (var i = 0; i < 100; i++) {
    final state = container.read(reportItemProvider);
    if (state.title.isNotEmpty) return state;
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  return container.read(reportItemProvider);
}

void main() {
  late File file;

  setUp(() async {
    final folder = await Directory.systemTemp.createTemp('link_restart');
    addTearDown(() => folder.delete(recursive: true));
    file = File('${folder.path}/drafts.sqlite');
  });

  for (final removed in [false, true]) {
    test(
      removed
          ? 'a removed link stays removed after restart'
          : 'the link survives a restart',
      () async {
        final (first, firstDatabase) = _start(file);
        final form = first.read(reportItemProvider.notifier);
        expect(await form.startFoundReport(_lost), isTrue);
        if (removed) {
          form.removeLink();
          expect(await form.saveDraftNow(), isTrue);
        }
        first.dispose();
        await firstDatabase.close();

        final (second, secondDatabase) = _start(file);
        final state = await _restored(second);

        expect(state.title, 'Keys');
        expect(state.reportType, ReportType.found);
        expect(state.matchedItemId, removed ? isNull : 'lost-1');

        second.dispose();
        await secondDatabase.close();
      },
    );
  }
}
