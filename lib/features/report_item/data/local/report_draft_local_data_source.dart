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
    String? matchedItemId,
  });

  Future<ReportDraftRow?> load();

  Future<void> clear();
}

class ReportDraftLocalDataSource implements ReportDraftStorage {
  ReportDraftLocalDataSource(this.database, this.userId);

  final AppDatabase database;

  /// The signed-in user who owns the draft, or null when signed out.
  final String? userId;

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
    final owner = userId;
    if (owner == null) return;

    final draft = ReportDraftsCompanion.insert(
      id: owner,
      reportType: reportType,
      title: title,
      description: description,
      category: Value(category),
      location: location,
      handoverPoint: handoverPoint,
      imagePath: Value(imagePath),
      matchedItemId: Value(matchedItemId),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    await database.into(database.reportDrafts).insertOnConflictUpdate(draft);
  }

  @override
  Future<ReportDraftRow?> load() async {
    final owner = userId;
    if (owner == null) return null;

    final query = database.select(database.reportDrafts)
      ..where((draft) => draft.id.equals(owner));

    return query.getSingleOrNull();
  }

  @override
  Future<void> clear() async {
    final owner = userId;
    if (owner == null) return;

    await (database.delete(
      database.reportDrafts,
    )..where((draft) => draft.id.equals(owner))).go();
  }
}

class InMemoryReportDraftStorage implements ReportDraftStorage {
  InMemoryReportDraftStorage(this.drafts, this.userId);

  final Map<String, ReportDraftRow> drafts;
  final String? userId;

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
    final owner = userId;
    if (owner == null) return;

    drafts[owner] = ReportDraftRow(
      id: owner,
      reportType: reportType,
      title: title,
      description: description,
      category: category,
      location: location,
      handoverPoint: handoverPoint,
      imagePath: imagePath,
      matchedItemId: matchedItemId,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<ReportDraftRow?> load() async => drafts[userId];

  @override
  Future<void> clear() async {
    drafts.remove(userId);
  }
}
