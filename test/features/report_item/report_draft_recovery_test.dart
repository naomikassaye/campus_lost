import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

import '../../helpers/report_draft_fakes.dart';

class _DraftWithLostPhoto extends FakeDraftStorage {
  @override
  Future<ReportDraftRow?> load() async => const ReportDraftRow(
    id: 'user-1',
    reportType: 'found',
    title: 'Blue bag',
    description: 'A bag',
    location: '4 Kilo',
    handoverPoint: 'Security office',
    imagePath: 'missing.jpg',
    updatedAt: 0,
  );
}

void main() {
  test('a missing draft photo keeps the text and asks to reselect', () async {
    final container = ProviderContainer(
      overrides: [
        reportDraftLocalDataSourceProvider.overrideWithValue(
          _DraftWithLostPhoto(),
        ),
        reportDraftImageStorageProvider.overrideWithValue(
          FakeDraftImageStorage(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(reportItemProvider, (_, _) {});
    await pumpEventQueue();

    final state = container.read(reportItemProvider);
    expect(state.title, 'Blue bag');
    expect(state.selectedImage, isNull);
    expect(state.imageError, contains('Your saved photo is missing'));
  });

  test('upgrading from version 1 adds the drafts table', () async {
    final directory = await Directory.systemTemp.createTemp('campus_lost');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/db.sqlite');

    final old = AppDatabase.forFile(file);
    await old.customStatement(
      'ALTER TABLE cached_items DROP COLUMN matched_item_id',
    );
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();

    final upgraded = AppDatabase.forFile(file);
    final drafts = ReportDraftLocalDataSource(upgraded, 'user-1');
    await drafts.save(
      reportType: 'lost',
      title: 'Blue bag',
      description: '',
      location: '',
      handoverPoint: '',
    );

    expect((await drafts.load())?.title, 'Blue bag');
    await upgraded.close();
  });
  test('a draft restores the Other category', () async {
    final container = ProviderContainer(
      overrides: [
        reportDraftLocalDataSourceProvider.overrideWithValue(_DraftWithOther()),
        reportDraftImageStorageProvider.overrideWithValue(
          FakeDraftImageStorage(),
        ),
      ],
    );

    addTearDown(container.dispose);

    container.listen(reportItemProvider, (_, _) {});
    await pumpEventQueue();

    expect(container.read(reportItemProvider).category, ItemCategory.other);
  });
}

class _DraftWithOther extends FakeDraftStorage {
  @override
  Future<ReportDraftRow?> load() async => const ReportDraftRow(
    id: 'user-1',
    reportType: 'lost',
    title: 'Umbrella',
    description: 'Blue umbrella',
    category: 'other',
    location: '4 Kilo',
    handoverPoint: '',
    updatedAt: 0,
  );
}
