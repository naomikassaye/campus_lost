import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';

class InMemoryReportPhotoRepository implements ReportPhotoRepository {
  final _photos = <String, Uint8List>{};

  @override
  Future<String> upload(String ownerId, XFile photo) async {
    final bytes = await readReportPhoto(photo);
    final path = 'item-photos/$ownerId/${newReportIdentifier()}';
    _photos[path] = bytes;
    return path;
  }

  @override
  Future<Uint8List> download(String path) async {
    final bytes = _photos[path];
    if (bytes == null) throw const NotFoundException('Photo unavailable.');
    return bytes;
  }

  @override
  Future<void> delete(String path) async {
    _photos.remove(path);
  }
}
