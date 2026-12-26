import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/image_labelling/domain/image_labelling_service.dart';
import 'package:campus_lost/features/image_labelling/presentation/providers/ai_consent_provider.dart';
import 'package:campus_lost/features/image_labelling/presentation/providers/image_labelling_provider.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

const aiDisclosureText =
    'AI can suggest a category from this photo. The analysis runs on your '
    'device and the photo is not sent to an AI server. The model only knows '
    'keys, ID cards, calculators and chargers, and it can be wrong. You can '
    'always choose the category yourself.';

String _failureMessage(LabellingFailure reason) => switch (reason) {
  LabellingFailure.unreadableImage =>
    'This photo could not be read. Try another photo or choose the category '
        'yourself.',
  LabellingFailure.unavailable =>
    'AI suggestions are not available on this device. Choose the category '
        'yourself.',
  LabellingFailure.timedOut =>
    'The analysis took too long. Try again or choose the category yourself.',
  LabellingFailure.failed =>
    'The analysis failed. Try again or choose the category yourself.',
};

class CategorySuggestionSection extends ConsumerWidget {
  const CategorySuggestionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagePath = ref.watch(
      reportItemProvider.select((report) => report.selectedImage?.path),
    );
    final isSubmitting = ref.watch(
      reportItemProvider.select((report) => report.isSubmitting),
    );
    final category = ref.watch(
      reportItemProvider.select((report) => report.category),
    );
    final consent = ref.watch(aiConsentProvider);
    final labelling = ref.watch(imageLabellingProvider);

    if (imagePath == null) return const SizedBox.shrink();

    void suggest() {
      ref.read(aiConsentProvider.notifier).grant();
      unawaited(
        ref
            .read(imageLabellingProvider.notifier)
            .analyse(imagePath, hasConsent: true),
      );
    }

    final decline = ref.read(aiConsentProvider.notifier).decline;
    final labeller = ref.read(imageLabellingProvider.notifier);

    VoidCallback? unlessSubmitting(VoidCallback action) =>
        isSubmitting ? null : action;

    Widget primary(String label, VoidCallback action) =>
        FilledButton(onPressed: unlessSubmitting(action), child: Text(label));

    Widget secondary(String label, VoidCallback action) =>
        TextButton(onPressed: unlessSubmitting(action), child: Text(label));

    final String message;
    final List<Widget> actions;
    var isWorking = false;

    switch (consent) {
      case AiConsent.notAsked:
        message = aiDisclosureText;
        actions = [
          primary('Suggest category', suggest),
          secondary('Not now', decline),
        ];
      case AiConsent.declined:
        message = 'AI is off for this photo. Choose the category yourself.';
        actions = [
          secondary('Review AI option', () {
            ref.invalidate(aiConsentProvider);
          }),
        ];
      case AiConsent.granted:
        final turnOff = secondary('Turn off AI', decline);
        switch (labelling) {
          case LabellingIdle():
            message = 'No suggestion is shown.';
            actions = [primary('Suggest category', suggest), turnOff];
          case LabellingInProgress():
            isWorking = true;
            message = 'Analysing the photo on your device.';
            actions = [secondary('Cancel', labeller.reset), turnOff];
          case LabellingSuggested(:final suggestion):
            final name = suggestion.category.label;
            final isUsed = category == suggestion.category;
            message = isUsed
                ? 'Category set to $name. You can still change it above.'
                : 'Suggested: $name';
            actions = [
              if (!isUsed) primary('Use', labeller.acceptSuggestion),
              if (!isUsed) secondary('Dismiss', labeller.reset),
              turnOff,
            ];
          case LabellingNoSuggestion():
            message =
                'No suggestion for this photo. Choose the category '
                'yourself.';
            actions = [secondary('Try again', suggest), turnOff];
          case LabellingFailed(:final reason):
            message = _failureMessage(reason);
            final canRetry =
                reason == LabellingFailure.timedOut ||
                reason == LabellingFailure.failed;
            actions = [if (canRetry) primary('Retry', suggest), turnOff];
        }
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Category help',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Semantics(liveRegion: true, child: Text(message)),
              if (isWorking) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(
                  semanticsLabel: 'Analysing photo',
                ),
              ],
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
          ),
        ),
      ),
    );
  }
}
