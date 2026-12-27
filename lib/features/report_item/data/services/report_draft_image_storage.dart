import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

abstract interface class ReportDraftImageStorageService {
  Future<String> saveImage(XFile image);
  Future<void> deleteImage(String? imagePath);
  Future<bool> imageExists(String? imagePath);
}

class ReportDraftImageStorage implements ReportDraftImageStorageService {
  @override
  Future<String> saveImage(XFile image) async {
    final directory = await getApplicationDocumentsDirectory();

    final imageDirectory = Directory(
      path.join(directory.path, 'report_draft_images'),
    );

    if (!await imageDirectory.exists()) {
      await imageDirectory.create(recursive: true);
    }

    final extension = path.extension(image.path);
    final fileName = 'draft_${DateTime.now().microsecondsSinceEpoch}$extension';
    final savedPath = path.join(imageDirectory.path, fileName);

    await File(image.path).copy(savedPath);

    return savedPath;
  }

  @override
  Future<void> deleteImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return;

    final file = File(imagePath);

    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<bool> imageExists(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return false;

    return File(imagePath).exists();
  }
}

class WebReportDraftImageStorage implements ReportDraftImageStorageService {
  @override
  Future<String> saveImage(XFile image) async => image.path;

  @override
  Future<void> deleteImage(String? imagePath) async {}

  // A restored web photo would lose its file details, so ask for it again.
  @override
  Future<bool> imageExists(String? imagePath) async => false;
}
