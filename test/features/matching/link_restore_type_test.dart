import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

import '../../helpers/report_draft_fakes.dart';

class _SlowDraft extends FakeDraftStorage {
  final pending = Completer<ReportDraftRow?>();

  @override
  Future<ReportDraftRow?> load() => pending.future;
}

void main() {
  test('switching to Lost while loading drops the saved link', () async {
    final storage = _SlowDraft();
    final container = ProviderContainer(
      overrides: [
        reportDraftLocalDataSourceProvider.overrideWithValue(storage),
        reportDraftImageStorageProvider.overrideWithValue(
          FakeDraftImageStorage(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(reportItemProvider, (_, _) {});
    await pumpEventQueue();

    container.read(reportItemProvider.notifier).setReportType(ReportType.lost);
    storage.pending.complete(
      const ReportDraftRow(
        id: 'finder',
        reportType: 'found',
        title: 'Keys',
        description: '',
        location: '4 Kilo',
        handoverPoint: '',
        matchedItemId: 'lost-1',
        updatedAt: 0,
      ),
    );
    await pumpEventQueue();

    final state = container.read(reportItemProvider);
    expect(state.title, 'Keys');
    expect(state.reportType, ReportType.lost);
    expect(state.matchedItemId, isNull);
  });
}
