import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';

void main() {
  late Directory directory;
  late File file;
  late AppDatabase database;
  late ReportDraftLocalDataSource source;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('report_draft_test_');
    file = File('${directory.path}/drafts.sqlite');

    database = AppDatabase.forFile(file);
    source = ReportDraftLocalDataSource(database, 'user-a');
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  test('saves and loads an incomplete report draft', () async {
    await source.save(
      reportType: 'found',
      title: 'Lost keys',
      description: 'Keys near the library',
      category: 'keys',
      location: 'Main Library',
      handoverPoint: 'Library entrance',
      imagePath: '/photos/keys.jpg',
    );

    final draft = await source.load();

    expect(draft, isNotNull);
    expect(draft!.reportType, 'found');
    expect(draft.title, 'Lost keys');
    expect(draft.description, 'Keys near the library');
    expect(draft.category, 'keys');
    expect(draft.location, 'Main Library');
    expect(draft.handoverPoint, 'Library entrance');
    expect(draft.imagePath, '/photos/keys.jpg');
  });

  test('updates the existing draft instead of creating duplicates', () async {
    await source.save(
      reportType: 'lost',
      title: 'Old title',
      description: 'Old description',
      location: 'Campus',
      handoverPoint: '',
    );

    await source.save(
      reportType: 'lost',
      title: 'Updated title',
      description: 'Updated description',
      location: 'New location',
      handoverPoint: '',
    );

    final draft = await source.load();

    expect(draft, isNotNull);
    expect(draft!.title, 'Updated title');
    expect(draft.description, 'Updated description');

    final rows = await database.select(database.reportDrafts).get();

    expect(rows, hasLength(1));
  });

  test('clears the saved draft', () async {
    await source.save(
      reportType: 'lost',
      title: 'My draft',
      description: '',
      location: '',
      handoverPoint: '',
    );

    await source.clear();

    expect(await source.load(), isNull);
  });

  test('draft persists after closing and reopening the database', () async {
    await source.save(
      reportType: 'found',
      title: 'Calculator',
      description: 'Black calculator',
      category: 'calculators',
      location: 'Room 12',
      handoverPoint: 'Security office',
      imagePath: '/photos/calculator.jpg',
    );

    await database.close();

    database = AppDatabase.forFile(file);
    source = ReportDraftLocalDataSource(database, 'user-a');

    final draft = await source.load();

    expect(draft, isNotNull);
    expect(draft!.title, 'Calculator');
    expect(draft.description, 'Black calculator');
    expect(draft.category, 'calculators');
    expect(draft.location, 'Room 12');
    expect(draft.handoverPoint, 'Security office');
    expect(draft.imagePath, '/photos/calculator.jpg');
  });
  test('other category persists across database restart', () async {
    await source.save(
      reportType: 'found',
      title: 'Blue umbrella',
      description: 'Found near the library',
      category: 'other',
      location: '4 Kilo',
      handoverPoint: 'Security office',
    );

    await database.close();
    database = AppDatabase.forFile(file);
    source = ReportDraftLocalDataSource(database, 'user-a');

    final draft = await source.load();

    expect(draft, isNotNull);
    expect(draft!.category, 'other');
    expect(draft.title, 'Blue umbrella');
  });
  test('one user cannot see or clear another user\'s draft', () async {
    await source.save(
      reportType: 'lost',
      title: 'Private draft',
      description: '',
      location: '',
      handoverPoint: '',
    );

    final otherUser = ReportDraftLocalDataSource(database, 'user-b');

    expect(await otherUser.load(), isNull);

    await otherUser.clear();

    expect(await source.load(), isNotNull);
  });
}
