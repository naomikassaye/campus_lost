import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/image_picker_service.dart';
import '../../domain/models/report_item_enums.dart';
import '../../domain/models/report_item_state.dart';

class ReportItemNotifier extends Notifier<ReportItemState> {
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

  Future<void> pickImage(ReportImageSource source) async {
    if (state.isPickingImage || state.isSubmitting) return;

    state = state.copyWith(isPickingImage: true, imageError: null);

    try {
      final imagePicker = ref.read(imagePickerServiceProvider);
      final image = await imagePicker.pickImage(source);

      if (!ref.mounted) return;

      state = state.copyWith(
        selectedImage: image ?? state.selectedImage,
        isPickingImage: false,
        imageError: null,
      );
    } on PlatformException catch (error) {
      if (!ref.mounted) return;

      state = state.copyWith(
        isPickingImage: false,
        imageError: switch (error.code) {
          'camera_access_denied' || 'photo_access_denied' => 'Photo access was denied. Allow access in device settings and retry.',
          'camera_access_denied_without_prompt' ||
          'photo_access_denied_without_prompt' =>
            'Photo access is blocked. Open device settings to allow access.',
          'camera_access_restricted' || 'photo_access_restricted' =>
            'Photo access is restricted on this device.',
          'no_available_camera' || 'camera_unavailable' =>
            'No camera is available. Try selecting a photo instead.',
          _ => 'Unable to access the selected image source.',
        },
      );
    } catch (_) {
      if (!ref.mounted) return;

      state = state.copyWith(
        isPickingImage: false,
        imageError: 'Something went wrong while selecting the image.',
      );
    }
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

  void reset() {
    state = ReportItemState(formRevision: state.formRevision + 1);
  }
}

final reportItemProvider =
    NotifierProvider<ReportItemNotifier, ReportItemState>(
      ReportItemNotifier.new,
      isAutoDispose: true,
    );
