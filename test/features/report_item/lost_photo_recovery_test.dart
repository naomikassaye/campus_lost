import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/features/auth/domain/auth_user.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

import '../../helpers/report_draft_fakes.dart';

class MockImagePicker extends Mock implements ImagePicker {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('recovers the previous image and clears the owner marker', () async {
    SharedPreferences.setMockInitialValues({reportPickerOwnerKey: 'student-1'});

    final picker = MockImagePicker();
    final image = XFile('recovered.jpg');

    when(() => picker.retrieveLostData())
        .thenAnswer((_) async => LostDataResponse(files: [image]));

    final result = await recoverLostReportPhoto(picker: picker);

    expect(result?.ownerId, 'student-1');
    expect(result?.file, image);

    final preferences = await SharedPreferences.getInstance();

    expect(preferences.containsKey(reportPickerOwnerKey), isFalse);
  });

  test('recovery is discarded for a different account', () {
    final inbox = RecoveredPhotoInbox(
      RecoveredReportPhoto(ownerId: 'student-1', file: XFile('recovered.jpg')),
    );

    expect(inbox.take('student-2'), isNull);
    expect(inbox.hasPending, isFalse);
  });

  test('recovered photo is consumed only once', () {
    final image = XFile('recovered.jpg');

    final inbox = RecoveredPhotoInbox(
      RecoveredReportPhoto(ownerId: 'student-1', file: image),
    );

    expect(inbox.take('student-1')?.file, image);
    expect(inbox.take('student-1'), isNull);
  });

  test('notifier restores photo for the authenticated owner', () {
    final image = XFile('recovered.jpg');

    final container = ProviderContainer.test(
      overrides: [
        ...draftTestOverrides,
        currentUserProvider.overrideWithValue(
          const AuthUser(
            id: 'student-1',
            fullName: 'Test Student',
            email: 'test@aau.edu.et',
          ),
        ),
        recoveredReportPhotoProvider.overrideWithValue(
          RecoveredPhotoInbox(
            RecoveredReportPhoto(ownerId: 'student-1', file: image),
          ),
        ),
      ],
    );

    final notifier = container.read(reportItemProvider.notifier);

    expect(notifier.restoreLostPhoto(), contains('recovered'));
    expect(container.read(reportItemProvider).selectedImage, image);
    expect(notifier.restoreLostPhoto(), isNull);
  });
}
