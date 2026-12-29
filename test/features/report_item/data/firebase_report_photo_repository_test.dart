import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/report_item/data/firebase_report_photo_repository.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';

class _Storage extends Mock implements FirebaseStorage {}

class _Reference extends Mock implements Reference {}

class _Snapshot extends Fake implements TaskSnapshot {}

class _UploadTask extends Fake implements UploadTask {
  _UploadTask(this.result);

  final Future<TaskSnapshot> Function() result;

  @override
  Future<TaskSnapshot> timeout(
    Duration timeLimit, {
    FutureOr<TaskSnapshot> Function()? onTimeout,
  }) => result().timeout(timeLimit, onTimeout: onTimeout);
}

void main() {
  late _Storage storage;
  late _Reference reference;
  late FirebaseReportPhotoRepository repository;
  final path = 'item-photos/user-1/${newReportIdentifier()}';
  // The first bytes of a JPEG file, so the photo passes validation.
  final jpegBytes = Uint8List.fromList([0xff, 0xd8, 0xff, 0x00]);

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(SettableMetadata());
  });

  setUp(() {
    storage = _Storage();
    reference = _Reference();
    repository = FirebaseReportPhotoRepository(storage);
    when(() => storage.ref(path)).thenReturn(reference);
  });

  test('upload returns the photo path on success', () async {
    when(() => storage.ref(any())).thenReturn(reference);
    when(() => reference.putData(any(), any())).thenAnswer(
      (_) => _UploadTask(() async => _Snapshot()),
    );

    final result = await repository.upload(
      'user-1',
      XFile.fromData(jpegBytes),
    );

    expect(result, startsWith('item-photos/user-1/'));
    expect(isReportPhotoPath(result), isTrue);
    verify(() => reference.putData(any(), any())).called(1);
  });

  test('upload converts a Storage failure to an app error', () async {
    when(() => storage.ref(any())).thenReturn(reference);
    when(() => reference.putData(any(), any())).thenAnswer(
      (_) => _UploadTask(
        () async => throw FirebaseException(plugin: 'storage'),
      ),
    );

    await expectLater(
      repository.upload('user-1', XFile.fromData(jpegBytes)),
      throwsA(isA<NetworkException>()),
    );
  });

  test('rejects an invalid path before using Storage', () async {
    await expectLater(
      () => repository.download('invalid'),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      () => repository.delete('invalid'),
      throwsA(isA<ValidationException>()),
    );
    verifyZeroInteractions(storage);
  });

  test('download reports a missing photo when there is no data', () async {
    when(() => reference.getData(any())).thenAnswer((_) async => null);

    await expectLater(
      repository.download(path),
      throwsA(isA<NotFoundException>()),
    );
  });

  // Current behaviour: the Firebase error is not converted to an app error.
  test('delete passes on a Storage failure', () async {
    when(() => reference.delete())
        .thenAnswer((_) async => throw FirebaseException(plugin: 'storage'));

    await expectLater(
      repository.delete(path),
      throwsA(isA<FirebaseException>()),
    );
  });
}