import 'package:drift/drift.dart';

import 'package:campus_lost/features/feed/data/local/app_database.dart';

abstract interface class ReportDraftStorage {
  Future<void> save({
    required String reportType,
    required String title,
    required String description,
    String? category,
    required String location,
    required String handoverPoint,
    String? imagePath,
  });

  Future<ReportDraftRow?> load();

  Future<void> clear();
}

class ReportDraftLocalDataSource implements ReportDraftStorage {
  ReportDraftLocalDataSource(this.database);

  final AppDatabase database;

  static const String _draftId = 'current-report-draft';

  @override
  Future<void> save({
    required String reportType,
    required String title,
    required String description,
    String? category,
    required String location,
    required String handoverPoint,
    String? imagePath,
  }) async {
    final draft = ReportDraftsCompanion.insert(
      id: _draftId,
      reportType: reportType,
      title: title,
      description: description,
      category: Value(category),
      location: location,
      handoverPoint: handoverPoint,
      imagePath: Value(imagePath),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    await database.into(database.reportDrafts).insertOnConflictUpdate(draft);
  }

  @override
  Future<ReportDraftRow?> load() async {
    final query = database.select(database.reportDrafts)
      ..where((draft) => draft.id.equals(_draftId));

    return query.getSingleOrNull();
  }

  @override
  Future<void> clear() async {
    await (database.delete(
      database.reportDrafts,
    )..where((draft) => draft.id.equals(_draftId))).go();
  }
}
