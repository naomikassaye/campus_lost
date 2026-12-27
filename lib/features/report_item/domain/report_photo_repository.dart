import 'dart:math';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/core/errors/app_exception.dart';

const maxReportPhotoBytes = 5 * 1024 * 1024;

abstract interface class ReportPhotoRepository {
  Future<String> upload(String ownerId, XFile photo);
  Future<Uint8List> download(String path);
  Future<void> delete(String path);
}

String newReportIdentifier() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256),
  ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}

bool isReportPhotoPath(String path) =>
    RegExp(r'^item-photos/[A-Za-z0-9_-]+/[a-f0-9]{32}$').hasMatch(path);

String reportPhotoContentType(Uint8List bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xff &&
      bytes[1] == 0xd8 &&
      bytes[2] == 0xff) {
    return 'image/jpeg';
  }
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      String.fromCharCodes(bytes.sublist(1, 4)) == 'PNG' &&
      bytes[4] == 13 &&
      bytes[5] == 10 &&
      bytes[6] == 26 &&
      bytes[7] == 10) {
    return 'image/png';
  }
  if (bytes.length >= 12 &&
      String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
      String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
    return 'image/webp';
  }
  throw const ValidationException('Choose a JPEG, PNG, or WebP photo.');
}

Future<Uint8List> readReportPhoto(XFile photo) async {
  try {
    final length = await photo.length();
    if (length <= 0 || length > maxReportPhotoBytes) {
      throw const ValidationException('Choose a photo up to 5 MB.');
    }
    final bytes = await photo.readAsBytes();
    if (bytes.isEmpty || bytes.length > maxReportPhotoBytes) {
      throw const ValidationException('Choose a photo up to 5 MB.');
    }
    reportPhotoContentType(bytes);
    return bytes;
  } on ValidationException {
    rethrow;
  } catch (_) {
    throw const ValidationException(
      'Unable to read the photo. Choose it again.',
    );
  }
}
