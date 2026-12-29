import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/data/services/report_draft_image_storage.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

class FakeDraftStorage implements ReportDraftStorage {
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
  }) async {}

  @override
  Future<ReportDraftRow?> load() async => null;

  @override
  Future<void> clear() async {}
}

class FakeDraftImageStorage implements ReportDraftImageStorageService {
  @override
  Future<String> saveImage(XFile image) async => image.path;

  @override
  Future<void> deleteImage(String? imagePath) async {}

  @override
  Future<bool> imageExists(String? imagePath) async => false;
}

final draftTestOverrides = [
  reportDraftLocalDataSourceProvider.overrideWithValue(FakeDraftStorage()),
  reportDraftImageStorageProvider.overrideWithValue(FakeDraftImageStorage()),
];
