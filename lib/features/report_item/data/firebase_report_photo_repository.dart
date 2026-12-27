import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:firebase_storage/firebase_storage.dart'
    show FirebaseStorage, Reference, SettableMetadata;
import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';

class FirebaseReportPhotoRepository implements ReportPhotoRepository {
  FirebaseReportPhotoRepository(this.storage);

  final FirebaseStorage storage;

  Reference _reference(String path) {
    if (!isReportPhotoPath(path)) {
      throw const ValidationException('Invalid item photo reference.');
    }
    return storage.ref(path);
  }

  @override
  Future<String> upload(String ownerId, XFile photo) async {
    final bytes = await readReportPhoto(photo);
    final path = 'item-photos/$ownerId/${newReportIdentifier()}';
    final reference = _reference(path);
    final task = reference.putData(
      bytes,
      SettableMetadata(contentType: reportPhotoContentType(bytes)),
    );
    try {
      await task.timeout(const Duration(seconds: 30));
      return path;
    } on TimeoutException {
      try {
        await task.cancel().timeout(const Duration(seconds: 5));
      } catch (_) {
        // The native task may already have completed.
      }
      throw const NetworkException('Photo upload timed out. Please retry.');
    } on FirebaseException catch (error) {
      throw switch (error.code) {
        'unauthorized' || 'unauthenticated' => const PermissionException(
          'Photo upload is not permitted. Sign in and retry.',
        ),
        'quota-exceeded' => const ServerException(
          'Photo storage quota exceeded.',
          0,
        ),
        _ => const NetworkException('Photo upload failed. Please retry.'),
      };
    }
  }

  @override
  Future<Uint8List> download(String path) async {
    final bytes = await _reference(path)
        .getData(maxReportPhotoBytes)
        .timeout(const Duration(seconds: 15));
    if (bytes == null || bytes.isEmpty) {
      throw const NotFoundException('Photo unavailable.');
    }
    return bytes;
  }

  @override
  Future<void> delete(String path) => _reference(path).delete();
}
