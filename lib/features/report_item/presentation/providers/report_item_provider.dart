import 'dart:async';
import 'dart:convert';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/local/app_database.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/data/local/pending_submission_store.dart';
import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/data/services/report_draft_image_storage.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_state.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_photo_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

final reportDraftDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();

  ref.onDispose(() {
    database.close();
  });

  return database;
});

final webDraftsProvider = Provider<Map<String, ReportDraftRow>>((ref) => {});

final reportDraftLocalDataSourceProvider = Provider<ReportDraftStorage>((ref) {
  final userId = ref.watch(currentUserProvider.select((user) => user?.id));

  if (kIsWeb) {
    return InMemoryReportDraftStorage(ref.watch(webDraftsProvider), userId);
  }

  return ReportDraftLocalDataSource(
    ref.watch(reportDraftDatabaseProvider),
    userId,
  );
});

final reportDraftImageStorageProvider =
    Provider<ReportDraftImageStorageService>((ref) {
      if (kIsWeb) return WebReportDraftImageStorage();
      return ReportDraftImageStorage();
    });

final pendingSubmissionStoreProvider = Provider<PendingSubmissionStore>(
  (ref) => ref.watch(firebaseEnabledProvider)
      ? SharedPreferencesPendingSubmissionStore()
      : InMemoryPendingSubmissionStore(),
);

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
  int _generation = 0;
  bool _clearing = false;
  bool _typeTouched = false;
  Future<void> _queue = Future.value();

  /// Runs draft writes one at a time, in the order they were requested.
  Future<void> _enqueue(Future<void> Function() operation) {
    final result = _queue.then((_) => operation());
    _queue = result.catchError((Object _) {});
    return result;
  }

  /// The save that is waiting for the timer. It holds its own values, so it
  /// can still run after the form is closed.
  Future<void> Function()? _pendingSave;
  Future<void>? _restoring;

  PendingSubmission? _pending;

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

    _pending = null;
    _restoring = Future.microtask(_restoreDraft);

    return const ReportItemState();
  }

  Future<void> _restoreDraft() async {
    final generation = _generation;
    _typeTouched = false;

    try {
      final draft = await ref.read(reportDraftLocalDataSourceProvider).load();

      if (!ref.mounted || draft == null || generation != _generation) return;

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

      if (!ref.mounted || generation != _generation) return;

      // Anything entered while the draft was loading wins.
      String keep(String typed, String saved) => typed.isEmpty ? saved : typed;
      final edited = _pendingSave != null;
      final type = _typeTouched ? state.reportType : reportType;

      state = state.copyWith(
        reportType: type,
        title: keep(state.title, draft.title),
        description: keep(state.description, draft.description),
        category: state.category ?? category,
        location: keep(state.location, draft.location),
        handoverPoint: keep(state.handoverPoint, draft.handoverPoint),
        matchedItemId: type == ReportType.found
            ? state.matchedItemId ?? draft.matchedItemId
            : null,
        selectedImage: state.selectedImage ?? selectedImage,
        imageError: photoIsMissing && state.selectedImage == null
            ? 'Your saved photo is missing. Please select it again.'
            : null,
        formRevision: state.formRevision + 1,
      );
      if (edited) _scheduleSave();
    } catch (_) {
      // Keep the form usable if draft restoration fails.
    }
  }

  /// Captures the current form so it can be saved now or later.
  Future<void> Function() _snapshot() {
    final storage = ref.read(reportDraftLocalDataSourceProvider);
    final current = state;
    final generation = _clearing ? -1 : _generation;

    return () => _enqueue(() async {
      // Skip saves requested before or during a discard.
      if (generation != _generation) return;
      await storage.save(
        reportType: current.reportType.name,
        title: current.title,
        description: current.description,
        category: current.category?.name,
        location: current.location,
        handoverPoint: current.handoverPoint,
        imagePath: current.selectedImage?.path,
        matchedItemId: current.matchedItemId,
      );
    });
  }

  void _scheduleSave() {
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
    if (state.isSubmitting) return;
    _typeTouched = true;
    state = state.copyWith(
      reportType: type,
      handoverPoint: type == ReportType.lost ? '' : state.handoverPoint,
      matchedItemId: type == ReportType.lost ? null : state.matchedItemId,
    );
    _scheduleSave();
  }

  /// Replaces the draft with a found report linked to [lost].
  /// Returns false if the old draft could not be removed.
  Future<bool> startFoundReport(ItemReport lost) async {
    if (state.isSubmitting || state.isPickingImage) return false;

    await _restoring;
    if (!ref.mounted || !await discardDraft() || !ref.mounted) return false;

    _typeTouched = true;
    state = ReportItemState(
      reportType: ReportType.found,
      title: lost.title,
      category: lost.category,
      location: lost.location,
      matchedItemId: lost.id,
      formRevision: state.formRevision + 1,
    );

    return saveDraftNow();
  }

  void removeLink() {
    if (state.isSubmitting) return;
    state = state.copyWith(matchedItemId: null);
    _scheduleSave();
  }

  void setTitle(String value) {
    if (state.isSubmitting) return;
    state = state.copyWith(title: value);
    _scheduleSave();
  }

  void setDescription(String value) {
    if (state.isSubmitting) return;
    state = state.copyWith(description: value);
    _scheduleSave();
  }

  void setCategory(ItemCategory? value) {
    if (state.isSubmitting) return;
    state = state.copyWith(category: value);
    _scheduleSave();
  }

  void setLocation(String value) {
    if (state.isSubmitting) return;
    state = state.copyWith(location: value);
    _scheduleSave();
  }

  void setHandoverPoint(String value) {
    if (state.isSubmitting) return;
    state = state.copyWith(handoverPoint: value);
    _scheduleSave();
  }

  Future<String?> pickImage(ReportImageSource source) async {
    if (state.isPickingImage || state.isSubmitting) {
      return null;
    }

    final isCamera = source == ReportImageSource.camera;

    state = state.copyWith(isPickingImage: true, imageError: null);

    final oldPath = state.selectedImage?.path;

    final generation = _generation;

    try {
      final imagePicker = ref.read(imagePickerServiceProvider);
      final image = await imagePicker.pickImage(source);

      if (!ref.mounted) return null;

      if (generation != _generation) {
        state = state.copyWith(isPickingImage: false);
        return null;
      }

      if (image == null) {
        state = state.copyWith(isPickingImage: false);
        return isCamera
            ? 'Camera capture cancelled.'
            : 'Gallery selection cancelled.';
      }

      final permanentPath = await ref
          .read(reportDraftImageStorageProvider)
          .saveImage(image);

      if (!ref.mounted) return null;

      if (generation != _generation) {
        state = state.copyWith(isPickingImage: false);
        await _deletePhoto(permanentPath);
        return null;
      }

      state = state.copyWith(
        selectedImage: permanentPath == image.path
            ? image
            : XFile(permanentPath),
        isPickingImage: false,
        imageError: null,
      );

      // Delete the old photo only after the draft points to the new one.
      final saved = await saveDraftNow();
      if (saved && oldPath != null && oldPath != permanentPath && ref.mounted) {
        await _deletePhoto(oldPath);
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
    unawaited(_keepRecoveredPhoto(recovered.file!));

    return 'Your previous photo was recovered. Review it before submitting.';
  }

  /// Copies a recovered photo into draft storage so it survives a restart.
  Future<void> _keepRecoveredPhoto(XFile photo) async {
    try {
      await _restoring;
      if (!ref.mounted || state.selectedImage?.path != photo.path) return;

      final path = await ref
          .read(reportDraftImageStorageProvider)
          .saveImage(photo);

      if (!ref.mounted ||
          state.isSubmitting ||
          state.selectedImage?.path != photo.path) {
        return;
      }

      if (path == photo.path) return;

      state = state.copyWith(selectedImage: XFile(path));
      await saveDraftNow();
    } catch (_) {
      // The recovered photo stays usable even if it cannot be kept.
    }
  }

  Future<void> removeImage() async {
    if (state.isPickingImage || state.isSubmitting) return;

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
    final pendingStore = ref.read(pendingSubmissionStoreProvider);
    final userId = ref.read(currentUserProvider)?.id;

    return () async {
      _saveTimer?.cancel();
      _pendingSave = null;
      _generation++;
      _clearing = true;

      try {
        await _enqueue(storage.clear);
      } catch (_) {
        return false;
      } finally {
        _clearing = false;
      }

      try {
        if (userId != null) await pendingStore.clear(userId);
      } catch (_) {
        // A leftover ID is only reused for identical form content.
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
    if (ref.mounted) discarded ? reset() : _scheduleSave();
    return discarded;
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
        matchedItemId: report.reportType == ReportType.found
            ? report.matchedItemId
            : null,
        reporterId: user.id,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          DateTime.now().millisecondsSinceEpoch,
        ),
      );

      // Keep the draft in case the submission fails.
      await saveDraftNow();
      if (!ref.mounted) return null;
      final fingerprint = jsonEncode([
        item.type.name,
        item.title,
        item.description,
        item.category.name,
        item.location,
        item.handoverPoint,
        report.selectedImage?.path,
        if (item.matchedItemId != null) item.matchedItemId,
      ]);

      final linkedId = item.matchedItemId;
      if (linkedId != null) {
        // Ask the server, not the cache, so an old status is not trusted.
        final remote = ref.read(remoteItemRepositoryProvider);
        final lost = await remote.getById(linkedId);
        if (!ref.mounted) return null;

        if (lost == null ||
            lost.type != ReportType.lost ||
            lost.status != ItemStatus.open ||
            lost.reporterId == user.id) {
          // An earlier try may have saved it before the reply was lost.
          final earlier =
              _pending ??
              await ref.read(pendingSubmissionStoreProvider).load(user.id);
          // Only an unchanged retry may skip the check.
          final saved = earlier == null || earlier.fingerprint != fingerprint
              ? null
              : await remote.getById(earlier.id);
          if (!ref.mounted) return null;

          if (saved == null ||
              saved.reporterId != user.id ||
              saved.matchedItemId != linkedId) {
            return 'This lost item can no longer be linked. '
                'Tap Remove to submit without the link.';
          }
        }
      }
      final clearDraft = draftCleaner();
      final pendingStore = ref.read(pendingSubmissionStoreProvider);
      var pending = _pending;
      if (pending == null) {
        try {
          pending = await pendingStore.load(user.id);
        } catch (_) {
          // Without a saved ID this is treated as a new submission.
        }
      }

      if (pending != null && pending.fingerprint == fingerprint) {
        // A retry of the same report: reuse its ID and uploaded photo.
        item = item.copyWith(
          id: pending.id,
          createdAt: pending.createdAt,
          imageUrl: pending.imageUrl,
        );
      } else {
        if (report.selectedImage != null) {
          final path = await photos.upload(user.id, report.selectedImage!);

          item = item.copyWith(imageUrl: path);
        }

        if (!ref.mounted) return null;

        final submission = PendingSubmission(
          fingerprint: fingerprint,
          id: item.id,
          createdAt: item.createdAt,
          imageUrl: item.imageUrl,
        );
        _pending = submission;
        try {
          await pendingStore.save(user.id, submission);
        } catch (_) {
          // Retries still work until the app is closed.
        }
      }

      if (!ref.mounted) return null;

      if (ref.read(currentUserProvider)?.id != user.id) {
        throw const PermissionException('Sign in again before submitting.');
      }

      await items.add(item);
      final cleared = await clearDraft() || await clearDraft();

      if (!ref.mounted) return null;

      reset();

      return cleared
          ? 'Your item report has been submitted successfully.'
          : 'Your report was submitted, but the saved draft could not be '
                'removed. Please do not submit it again.';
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
    _saveTimer?.cancel();
    _pendingSave = null;
    _pending = null;
    state = ReportItemState(formRevision: state.formRevision + 1);
  }
}

final reportItemProvider =
    NotifierProvider<ReportItemNotifier, ReportItemState>(
      ReportItemNotifier.new,
      isAutoDispose: true,
    );
