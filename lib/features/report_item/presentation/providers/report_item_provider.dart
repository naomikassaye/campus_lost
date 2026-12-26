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

/// True when the latest automatic draft save failed.
class DraftSaveFailed extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final draftSaveFailedProvider = NotifierProvider<DraftSaveFailed, bool>(
  DraftSaveFailed.new,
);

class ReportItemNotifier extends Notifier<ReportItemState> {
  Timer? _saveTimer;
  bool _restoringDraft = false;

  /// The save that is waiting for the timer. It holds its own values, so it
  /// can still run after the form is closed.
  Future<void> Function()? _pendingSave;

  @override
  ReportItemState build() {
    // Rebuild the form when the signed-in account changes.
    ref.watch(reportDraftLocalDataSourceProvider);

    ref.onDispose(() {
      _saveTimer?.cancel();
      // Do not lose what was typed just before leaving the form.
      _pendingSave?.call().catchError((Object _) {});
      _pendingSave = null;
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

      final photoIsMissing = draft.imagePath != null && selectedImage == null;

      if (!ref.mounted) return;

      state = state.copyWith(
        reportType: reportType,
        title: draft.title,
        description: draft.description,
        category: category,
        location: draft.location,
        handoverPoint: draft.handoverPoint,
        selectedImage: selectedImage,
        imageError: photoIsMissing
            ? 'Your saved photo is missing. Please select it again.'
            : null,
        formRevision: state.formRevision + 1,
      );
    } catch (_) {
      // Keep the form usable if draft restoration fails.
    } finally {
      _restoringDraft = false;
    }
  }

  /// Captures the current form so it can be saved now or later.
  Future<void> Function() _snapshot() {
    final storage = ref.read(reportDraftLocalDataSourceProvider);
    final current = state;

    return () => storage.save(
      reportType: current.reportType.name,
      title: current.title,
      description: current.description,
      category: current.category?.name,
      location: current.location,
      handoverPoint: current.handoverPoint,
      imagePath: current.selectedImage?.path,
    );
  }

  void _scheduleSave() {
    if (_restoringDraft) return;

    _saveTimer?.cancel();
    _pendingSave = _snapshot();
    _saveTimer = Timer(const Duration(milliseconds: 500), saveDraftNow);
  }

  /// Saves the form immediately. Returns false if saving failed.
  Future<bool> saveDraftNow() async {
    if (!ref.mounted) return false;

    _saveTimer?.cancel();
    _pendingSave = null;

    final save = _snapshot();
    final status = ref.read(draftSaveFailedProvider.notifier);

    try {
      await save();
      if (ref.mounted) status.set(false);
      return true;
    } catch (_) {
      if (ref.mounted) status.set(true);
      return false;
    }
  }

  Future<void> _deletePhoto(String path) async {
    try {
      await ref.read(reportDraftImageStorageProvider).deleteImage(path);
    } catch (_) {
      // Photo cleanup is best-effort.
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

    final oldPath = state.selectedImage?.path;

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

      // Delete the old photo only after the draft points to the new one.
      final saved = await saveDraftNow();
      if (saved && oldPath != null && oldPath != permanentPath && ref.mounted) {
        await _deletePhoto(oldPath);
      }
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

  Future<void> removeImage() async {
    final oldPath = state.selectedImage?.path;

    state = state.copyWith(selectedImage: null, imageError: null);

    final saved = await saveDraftNow();
    if (saved && oldPath != null && ref.mounted) {
      await _deletePhoto(oldPath);
    }
  }

  void setSubmitting(bool value) {
    state = state.copyWith(isSubmitting: value);
  }

  void setImageError(String? value) {
    state = state.copyWith(imageError: value);
  }

  /// Returns a cleanup that still works if the form is closed while a
  /// report is being submitted.
  Future<bool> Function() draftCleaner() {
    final storage = ref.read(reportDraftLocalDataSourceProvider);
    final images = ref.read(reportDraftImageStorageProvider);
    final imagePath = state.selectedImage?.path;

    return () async {
      _saveTimer?.cancel();
      _pendingSave = null;

      try {
        await storage.clear();
      } catch (_) {
        return false;
      }

      try {
        await images.deleteImage(imagePath);
      } catch (_) {
        // Photo cleanup is best-effort.
      }
      return true;
    };
  }

  Future<bool> discardDraft() async {
    final discarded = await draftCleaner()();
    if (discarded && ref.mounted) reset();
    return discarded;
  }

  void reset() {
    _saveTimer?.cancel();
    _pendingSave = null;
    state = ReportItemState(formRevision: state.formRevision + 1);
  }
}

final reportItemProvider =
    NotifierProvider<ReportItemNotifier, ReportItemState>(
      ReportItemNotifier.new,
      isAutoDispose: true,
    );
