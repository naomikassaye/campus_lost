import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/core/firebase/firebase_storage_instance.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/report_item/data/firebase_report_photo_repository.dart';
import 'package:campus_lost/features/report_item/data/in_memory_report_photo_repository.dart';
import 'package:campus_lost/features/report_item/domain/report_photo_repository.dart';

final reportPhotoRepositoryProvider = Provider<ReportPhotoRepository>((ref) {
  if (!ref.watch(firebaseEnabledProvider)) {
    return InMemoryReportPhotoRepository();
  }
  return FirebaseReportPhotoRepository(campusStorage());
});

final reportPhotoBytesProvider = FutureProvider.family<Uint8List, String>(
  (ref, path) {
    final user = ref.watch(currentUserProvider);
    if (ref.watch(firebaseEnabledProvider) && user == null) {
      throw const PermissionException('Sign in to see item photos.');
    }
    return ref.watch(reportPhotoRepositoryProvider).download(path);
  },
  isAutoDispose: true,
  retry: (_, _) => null,
);
