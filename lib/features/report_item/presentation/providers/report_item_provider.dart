import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/data/services/report_draft_image_storage.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_state.dart';

final reportDraftDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();

  ref.onDispose(() {
    database.close();
  });

  return database;
});

final reportDraftLocalDataSourceProvider = Provider<ReportDraftStorage>((ref) {
  final userId = ref.watch(currentUserProvider.select((user) => user?.id));

  return ReportDraftLocalDataSource(
    ref.watch(reportDraftDatabaseProvider),
    userId,
  );
});

final reportDraftImageStorageProvider =
    Provider<ReportDraftImageStorageService>((ref) {
      return ReportDraftImageStorage();
    });

class ReportItemNotifier extends Notifier<ReportItemState> {
  Timer? _saveTimer;
  bool _restoringDraft = false;

  @override
  ReportItemState build() {
    // Rebuild the form when the signed-in account changes.
    ref.watch(reportDraftLocalDataSourceProvider);

    ref.onDispose(() {
      _saveTimer?.cancel();
    });

    Future.microtask(_restoreDraft);

    return const ReportItemState();
  }

  Future<void> _restoreDraft() async {
    _restoringDraft = true;

    try {
      final draft = await ref.read(reportDraftLocalDataSourceProvider).load();

      if (!ref.mounted || draft == null) return;

      final reportType = ReportType.values.firstWhere(
        (value) => value.name == draft.reportType,
        orElse: () => ReportType.lost,
      );

      final category = draft.category == null
          ? null
          : ItemCategory.values.firstWhere(
              (value) => value.name == draft.category,
              orElse: () => ItemCategory.keys,
            );

      XFile? selectedImage;

      if (draft.imagePath != null &&
          await ref
              .read(reportDraftImageStorageProvider)
              .imageExists(draft.imagePath)) {
        selectedImage = XFile(draft.imagePath!);
      }

      if (!ref.mounted) return;

      state = state.copyWith(
        reportType: reportType,
        title: draft.title,
        description: draft.description,
        category: category,
        location: draft.location,
        handoverPoint: draft.handoverPoint,
        selectedImage: selectedImage,
        formRevision: state.formRevision + 1,
      );
    } catch (_) {
      // Keep the form usable if draft restoration fails.
    } finally {
      _restoringDraft = false;
    }
  }

  void _scheduleSave() {
    if (_restoringDraft) return;

    _saveTimer?.cancel();

    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      _saveDraft();
    });
  }

  Future<void> _saveDraft() async {
    if (!ref.mounted || _restoringDraft) return;

    final current = state;

    try {
      await ref
          .read(reportDraftLocalDataSourceProvider)
          .save(
            reportType: current.reportType.name,
            title: current.title,
            description: current.description,
            category: current.category?.name,
            location: current.location,
            handoverPoint: current.handoverPoint,
            imagePath: current.selectedImage?.path,
          );
    } catch (_) {
      // Draft save failure should not prevent form editing.
    }
  }

  void setReportType(ReportType type) {
    state = state.copyWith(
      reportType: type,
      handoverPoint: type == ReportType.lost ? '' : state.handoverPoint,
    );
    _scheduleSave();
  }

  void setTitle(String value) {
    state = state.copyWith(title: value);
    _scheduleSave();
  }

  void setDescription(String value) {
    state = state.copyWith(description: value);
    _scheduleSave();
  }

  void setCategory(ItemCategory? value) {
    state = state.copyWith(category: value);
    _scheduleSave();
  }

  void setLocation(String value) {
    state = state.copyWith(location: value);
    _scheduleSave();
  }

  void setHandoverPoint(String value) {
    state = state.copyWith(handoverPoint: value);
    _scheduleSave();
  }

  Future<void> pickImage(ReportImageSource source) async {
    if (state.isPickingImage) return;

    state = state.copyWith(isPickingImage: true, imageError: null);

    try {
      final imagePicker = ref.read(imagePickerServiceProvider);
      final image = await imagePicker.pickImage(source);

      if (!ref.mounted) return;

      if (image == null) {
        state = state.copyWith(isPickingImage: false);
        return;
      }

      final permanentPath = await ref
          .read(reportDraftImageStorageProvider)
          .saveImage(image);

      if (!ref.mounted) return;

      state = state.copyWith(
        selectedImage: XFile(permanentPath),
        isPickingImage: false,
        imageError: null,
      );

      _scheduleSave();
    } on PlatformException {
      if (!ref.mounted) return;

      state = state.copyWith(
        isPickingImage: false,
        imageError: 'Unable to access the selected image source.',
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
    final oldPath = state.selectedImage?.path;

    state = state.copyWith(selectedImage: null, imageError: null);

    if (oldPath != null) {
      ref.read(reportDraftImageStorageProvider).deleteImage(oldPath);
    }

    _scheduleSave();
  }

  void setSubmitting(bool value) {
    state = state.copyWith(isSubmitting: value);
  }

  void setImageError(String? value) {
    state = state.copyWith(imageError: value);
  }

  Future<void> clearSavedDraft() async {
    _saveTimer?.cancel();

    final imagePath = state.selectedImage?.path;

    try {
      await ref.read(reportDraftLocalDataSourceProvider).clear();
    } catch (_) {
      // Draft cleanup should not affect successful report submission.
    }

    if (imagePath != null) {
      try {
        await ref.read(reportDraftImageStorageProvider).deleteImage(imagePath);
      } catch (_) {
        // Image cleanup is best-effort.
      }
    }
  }

  void reset() {
    _saveTimer?.cancel();
    state = ReportItemState(formRevision: state.formRevision + 1);
  }
}

final reportItemProvider =
    NotifierProvider<ReportItemNotifier, ReportItemState>(
      ReportItemNotifier.new,
      isAutoDispose: true,
    );
