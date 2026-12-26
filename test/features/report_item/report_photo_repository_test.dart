import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/report_item/data/in_memory_report_photo_repository.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';

void main() {
  final jpeg = Uint8List.fromList([255, 216, 255, 224]);

  test('recognizes supported signatures and rejects invalid data', () {
    expect(reportPhotoContentType(jpeg), 'image/jpeg');
    expect(
      reportPhotoContentType(
        Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
      ),
      'image/png',
    );
    expect(
      reportPhotoContentType(Uint8List.fromList('RIFF0000WEBP'.codeUnits)),
      'image/webp',
    );
    expect(
      () => reportPhotoContentType(Uint8List(4)),
      throwsA(isA<ValidationException>()),
    );
  });

  test('rejects empty and oversized photos before upload', () async {
    for (final bytes in [Uint8List(0), Uint8List(maxReportPhotoBytes + 1)]) {
      await expectLater(
        readReportPhoto(XFile.fromData(bytes)),
        throwsA(isA<ValidationException>()),
      );
    }
  });

  test('mock storage round trips bytes and deletes photos', () async {
    final repository = InMemoryReportPhotoRepository();
    final path = await repository.upload('owner', XFile.fromData(jpeg));
    expect(path, startsWith('item-photos/owner/'));
    expect(isReportPhotoPath(path), isTrue);
    expect(await repository.download(path), jpeg);
    await repository.delete(path);
    await expectLater(
      repository.download(path),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('only expected storage paths are accepted', () {
    expect(isReportPhotoPath('https://example.com/photo.jpg'), isFalse);
    expect(isReportPhotoPath('/local/photo.jpg'), isFalse);
    expect(
      isReportPhotoPath('item-photos/../0123456789abcdef0123456789abcdef'),
      isFalse,
    );
    expect(
      isReportPhotoPath('item-photos/owner/0123456789abcdef0123456789abcdef'),
      isTrue,
    );
  });
}
