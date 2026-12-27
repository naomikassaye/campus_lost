import 'package:campus_lost/features/report_item/data/services/report_draft_image_storage.dart';
import 'package:image_picker/image_picker.dart';

/// Keeps the picked photo's path, without touching the file system.
class FakeDraftImageStorage implements ReportDraftImageStorageService {
  @override
  Future<String> saveImage(XFile image) async => image.path;

  @override
  Future<void> deleteImage(String? imagePath) async {}

  @override
  Future<bool> imageExists(String? imagePath) async => imagePath != null;
}
