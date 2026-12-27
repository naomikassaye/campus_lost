import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/image_labelling/data/ml_kit_image_labelling_service.dart';
import 'package:campus_lost/features/image_labelling/domain/category_suggestion.dart';
import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';
import 'package:campus_lost/features/image_labelling/domain/image_labelling_service.dart';
import 'package:campus_lost/features/image_labelling/presentation/providers/ai_consent_provider.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

final imageLabellingServiceProvider = Provider<ImageLabellingService>((ref) {
  final service = MlKitImageLabellingService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

final labellingTimeoutProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 10),
);

sealed class LabellingState {
  const LabellingState();
}

final class LabellingIdle extends LabellingState {
  const LabellingIdle();
}

final class LabellingInProgress extends LabellingState {
  const LabellingInProgress(this.imagePath);

  final String imagePath;
}

final class LabellingSuggested extends LabellingState {
  const LabellingSuggested(this.suggestion, this.labels);

  final CategorySuggestion suggestion;
  final List<DetectedLabel> labels;
}

final class LabellingNoSuggestion extends LabellingState {
  const LabellingNoSuggestion(this.labels);

  final List<DetectedLabel> labels;
}

final class LabellingFailed extends LabellingState {
  const LabellingFailed(this.reason);

  final LabellingFailure reason;
}

class ImageLabellingNotifier extends Notifier<LabellingState> {
  int _request = 0;

  @override
  LabellingState build() {
    ref.listen(
      reportItemProvider.select((report) => report.selectedImage?.path),
      (_, _) => reset(),
    );
    ref.listen(reportItemProvider.select((report) => report.isSubmitting), (
      _,
      isSubmitting,
    ) {
      if (isSubmitting) reset();
    });
    ref.listen(aiConsentProvider, (_, consent) {
      if (consent != AiConsent.granted) reset();
    });
    return const LabellingIdle();
  }

  Future<void> analyse(String imagePath, {required bool hasConsent}) async {
    if (!hasConsent || ref.read(reportItemProvider).isSubmitting) {
      reset();
      return;
    }

    final current = state;
    if (current is LabellingInProgress && current.imagePath == imagePath) {
      return;
    }

    final request = ++_request;
    state = LabellingInProgress(imagePath);

    LabellingState result;
    try {
      final labels = await ref
          .read(imageLabellingServiceProvider)
          .labelImage(imagePath)
          .timeout(ref.read(labellingTimeoutProvider));
      final suggestion = suggestCategory(labels);
      result = suggestion == null
          ? LabellingNoSuggestion(List.unmodifiable(labels))
          : LabellingSuggested(suggestion, List.unmodifiable(labels));
    } on TimeoutException {
      result = const LabellingFailed(LabellingFailure.timedOut);
    } on LabellingException catch (error) {
      result = LabellingFailed(error.reason);
    } catch (_) {
      result = const LabellingFailed(LabellingFailure.failed);
    }

    if (!ref.mounted || request != _request) return;
    state = result;
  }

  void acceptSuggestion() {
    final current = state;
    if (current is! LabellingSuggested) return;
    if (ref.read(reportItemProvider).isSubmitting) return;
    ref
        .read(reportItemProvider.notifier)
        .setCategory(current.suggestion.category);
  }

  void reset() {
    _request++;
    state = const LabellingIdle();
  }
}

final imageLabellingProvider =
    NotifierProvider.autoDispose<ImageLabellingNotifier, LabellingState>(
      ImageLabellingNotifier.new,
    );
