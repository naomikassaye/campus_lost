import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/image_picker_service.dart';
import '../../domain/models/report_item_enums.dart';
import '../../domain/models/report_item_state.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_photo_provider.dart';

class ReportItemNotifier extends Notifier<ReportItemState> {
  ItemReport? _pendingItem;
  String? _pendingPhotoPath;

  @override
  ReportItemState build() {
    return const ReportItemState();
  }

  void setReportType(ReportType type) {
    if (state.isSubmitting) return;
    state = state.copyWith(
      reportType: type,
      handoverPoint: type == ReportType.lost ? '' : state.handoverPoint,
    );
  }

  void setTitle(String value) {
    if (state.isSubmitting) return;
    state = state.copyWith(title: value);
  }

  void setDescription(String value) {
    if (state.isSubmitting) return;
    state = state.copyWith(description: value);
  }

  void setCategory(ItemCategory? value) {
    if (state.isSubmitting) return;
    state = state.copyWith(category: value);
  }

  void setLocation(String value) {
    if (state.isSubmitting) return;
    state = state.copyWith(location: value);
  }

  void setHandoverPoint(String value) {
    if (state.isSubmitting) return;
    state = state.copyWith(handoverPoint: value);
  }

  Future<String?> pickImage(ReportImageSource source) async {
    if (state.isPickingImage || state.isSubmitting) {
      return null;
    }

    final isCamera = source == ReportImageSource.camera;

    state = state.copyWith(isPickingImage: true, imageError: null);

    try {
      final imagePicker = ref.read(imagePickerServiceProvider);
      final image = await imagePicker.pickImage(source);

      if (!ref.mounted) return null;

      state = state.copyWith(
        selectedImage: image ?? state.selectedImage,
        isPickingImage: false,
        imageError: null,
      );

      if (image == null) {
        return isCamera
            ? 'Camera capture cancelled.'
            : 'Gallery selection cancelled.';
      }

      return isCamera
          ? 'Photo captured successfully.'
          : 'Photo selected successfully.';
    } on PlatformException catch (error) {
      if (!ref.mounted) return null;

      state = state.copyWith(
        isPickingImage: false,
        imageError: switch (error.code) {
          'camera_access_denied' => 'Camera access was denied. Allow access in device settings and retry.',
          'photo_access_denied' => 'Gallery access was denied. Allow access in device settings and retry.',
          'camera_access_denied_without_prompt' =>
            'Camera access is blocked. Open device settings to allow access.',
          'photo_access_denied_without_prompt' =>
            'Gallery access is blocked. Open device settings to allow access.',
          'camera_access_restricted' =>
            'Camera access is restricted on this device.',
          'photo_access_restricted' =>
            'Gallery access is restricted on this device.',
          'no_available_camera' || 'camera_unavailable' =>
            'No camera is available. Try selecting a photo instead.',
          _ => 'Unable to access the selected image source.',
        },
      );

      return null;
    } catch (_) {
      if (!ref.mounted) return null;

      state = state.copyWith(
        isPickingImage: false,
        imageError: 'Something went wrong while selecting the image.',
      );

      return null;
    }
  }

  String? restoreLostPhoto() {
    final inbox = ref.read(recoveredReportPhotoProvider);

    if (!inbox.hasPending) return null;

    final recovered = inbox.take(ref.read(currentUserProvider)?.id);

    if (recovered == null ||
        state.isSubmitting ||
        state.isPickingImage ||
        state.selectedImage != null) {
      return null;
    }

    if (recovered.error != null) {
      state = state.copyWith(imageError: recovered.error);
      return null;
    }

    if (recovered.file == null) return null;

    state = state.copyWith(selectedImage: recovered.file, imageError: null);

    return 'Your previous photo was recovered. Review it before submitting.';
  }

  void removeImage() {
    if (state.isPickingImage || state.isSubmitting) return;
    state = state.copyWith(selectedImage: null, imageError: null);
  }

  void setSubmitting(bool value) {
    state = state.copyWith(isSubmitting: value);
  }

  void setImageError(String? value) {
    state = state.copyWith(imageError: value);
  }

  Future<String?> submitReport() async {
    final report = state;

    if (report.isSubmitting || report.isPickingImage) {
      return null;
    }

    if (report.reportType == ReportType.found && report.selectedImage == null) {
      setImageError('Please add a photo of the found item.');
      return 'Please add a photo before continuing.';
    }

    final user = ref.read(currentUserProvider);

    if (user == null) {
      return 'Please sign in before submitting a report.';
    }

    final category = report.category;

    if (category == null ||
        report.title.trim().isEmpty ||
        report.description.trim().isEmpty ||
        report.location.trim().isEmpty ||
        (report.reportType == ReportType.found &&
            report.handoverPoint.trim().isEmpty)) {
      return 'Please correct the errors in the form.';
    }

    setSubmitting(true);

    try {
      final items = ref.read(itemsProvider.notifier);
      final photos = ref.read(reportPhotoRepositoryProvider);

      var item = ItemReport(
        id: 'report-${newReportIdentifier()}',
        type: report.reportType,
        title: report.title.trim(),
        description: report.description.trim(),
        category: category,
        location: report.location.trim(),
        handoverPoint: report.reportType == ReportType.found
            ? report.handoverPoint.trim()
            : null,
        reporterId: user.id,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          DateTime.now().millisecondsSinceEpoch,
        ),
      );

      final pending = _pendingItem;

      if (pending != null &&
          _pendingPhotoPath == report.selectedImage?.path &&
          item.copyWith(
                id: pending.id,
                createdAt: pending.createdAt,
                imageUrl: pending.imageUrl,
              ) ==
              pending) {
        item = pending;
      } else {
        if (report.selectedImage != null) {
          final path = await photos.upload(user.id, report.selectedImage!);

          item = item.copyWith(imageUrl: path);
        }

        if (!ref.mounted) return null;

        _pendingItem = item;
        _pendingPhotoPath = report.selectedImage?.path;
      }

      if (!ref.mounted) return null;

      if (ref.read(currentUserProvider)?.id != user.id) {
        throw const PermissionException('Sign in again before submitting.');
      }

      await items.add(item);

      if (!ref.mounted) return null;

      reset();

      return 'Your item report has been submitted successfully.';
    } catch (error) {
      return error is AppException
          ? describeFailure(error)
          : 'Unable to submit your report. Please try again.';
    } finally {
      if (ref.mounted) {
        setSubmitting(false);
      }
    }
  }

  void reset() {
    _pendingItem = null;
    _pendingPhotoPath = null;

    state = ReportItemState(formRevision: state.formRevision + 1);
  }
}

final reportItemProvider =
    NotifierProvider<ReportItemNotifier, ReportItemState>(
      ReportItemNotifier.new,
      isAutoDispose: true,
    );
