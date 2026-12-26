import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';

enum ReportImageSource { camera, gallery }

const reportPickerOwnerKey = 'report_picker_owner_v1';

abstract interface class ImagePickerService {
  Future<XFile?> pickImage(ReportImageSource source);
}

class RecoveredReportPhoto {
  const RecoveredReportPhoto({required this.ownerId, this.file, this.error});

  final String ownerId;
  final XFile? file;
  final String? error;
}

class RecoveredPhotoInbox {
  RecoveredPhotoInbox([this._pending]);

  RecoveredReportPhoto? _pending;

  bool get hasPending => _pending != null;

  RecoveredReportPhoto? take(String? userId) {
    final recovered = _pending;
    _pending = null;

    if (recovered == null || recovered.ownerId != userId) {
      return null;
    }

    return recovered;
  }
}

final recoveredReportPhotoProvider = Provider<RecoveredPhotoInbox>(
  (ref) => RecoveredPhotoInbox(),
);

Future<RecoveredReportPhoto?> recoverLostReportPhoto({
  ImagePicker? picker,
}) async {
  SharedPreferences? preferences;
  String? ownerId;

  try {
    preferences = await SharedPreferences.getInstance();
    ownerId = preferences.getString(reportPickerOwnerKey);

    final response = await (picker ?? ImagePicker()).retrieveLostData();

    if (ownerId == null || response.isEmpty) {
      return null;
    }

    final files = response.files;

    if (files != null && files.isNotEmpty) {
      return RecoveredReportPhoto(ownerId: ownerId, file: files.first);
    }

    return RecoveredReportPhoto(
      ownerId: ownerId,
      error: 'Unable to recover the previous photo. Please select it again.',
    );
  } catch (_) {
    if (ownerId == null) return null;

    return RecoveredReportPhoto(
      ownerId: ownerId,
      error: 'Unable to recover the previous photo. Please select it again.',
    );
  } finally {
    if (preferences != null) {
      try {
        await preferences.remove(reportPickerOwnerKey);
      } catch (_) {
        // Cleanup failure must not prevent application startup.
      }
    }
  }
}

class ImagePickerServiceImpl implements ImagePickerService {
  ImagePickerServiceImpl({ImagePicker? picker, this.currentUserId})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  final String? Function()? currentUserId;

  @override
  Future<XFile?> pickImage(ReportImageSource source) async {
    SharedPreferences? preferences;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      preferences = await SharedPreferences.getInstance();

      final ownerId = currentUserId?.call();

      if (ownerId != null) {
        await preferences.setString(reportPickerOwnerKey, ownerId);
      } else {
        await preferences.remove(reportPickerOwnerKey);
      }
    }

    try {
      return await _picker.pickImage(
        source: source == ReportImageSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );
    } finally {
      if (preferences != null) {
        await preferences.remove(reportPickerOwnerKey);
      }
    }
  }
}

final imagePickerServiceProvider = Provider<ImagePickerService>((ref) {
  return ImagePickerServiceImpl(
    currentUserId: () => ref.read(currentUserProvider)?.id,
  );
});
