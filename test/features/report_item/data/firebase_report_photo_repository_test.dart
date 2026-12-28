import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/report_item/data/firebase_report_photo_repository.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';

class _Storage extends Mock implements FirebaseStorage {}

class _Reference extends Mock implements Reference {}

void main() {
  late _Storage storage;
  late _Reference reference;
  late FirebaseReportPhotoRepository repository;
  final path = 'item-photos/user-1/${newReportIdentifier()}';

  setUp(() {
    storage = _Storage();
    reference = _Reference();
    repository = FirebaseReportPhotoRepository(storage);
    when(() => storage.ref(path)).thenReturn(reference);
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
