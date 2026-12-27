import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/image_labelling/presentation/providers/ai_consent_provider.dart';
import 'package:campus_lost/features/image_labelling/presentation/providers/image_labelling_provider.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

import 'package:campus_lost/features/report_item/data/local/report_draft_local_data_source.dart';

import '../../helpers/fake_draft_image_storage.dart';
import 'fakes.dart';

void main() {
  late FakeLabeller labeller;
  late ProviderContainer container;

  setUp(() {
    labeller = FakeLabeller();
    container = ProviderContainer.test(
      overrides: [
        reportDraftLocalDataSourceProvider.overrideWithValue(
          InMemoryReportDraftStorage({}, null),
        ),
        reportDraftImageStorageProvider.overrideWithValue(
          FakeDraftImageStorage(),
        ),
        imageLabellingServiceProvider.overrideWithValue(labeller),
        imagePickerServiceProvider.overrideWithValue(FakePicker()),
      ],
    );
    container.listen(reportItemProvider, (_, _) {});
    container.listen(aiConsentProvider, (_, _) {});
    container.listen(imageLabellingProvider, (_, _) {});
  });

  Future<void> pick() => container
      .read(reportItemProvider.notifier)
      .pickImage(ReportImageSource.gallery);

  Future<void> analyse() => container
      .read(imageLabellingProvider.notifier)
      .analyse('a.jpg', hasConsent: true);

  LabellingState state() => container.read(imageLabellingProvider);

  test('consent starts again for a new photo', () async {
    await pick();
    container.read(aiConsentProvider.notifier).grant();

    await pick();

    expect(container.read(aiConsentProvider), AiConsent.notAsked);
  });

  test('withdrawing consent discards a late answer', () async {
    container.read(aiConsentProvider.notifier).grant();
    final pending = analyse();

    container.read(aiConsentProvider.notifier).decline();
    labeller.requests.single.complete(calculatorLabels);
    await pending;

    expect(state(), isA<LabellingIdle>());
  });

  test('starting submission discards a late answer', () async {
    final pending = analyse();

    container.read(reportItemProvider.notifier).setSubmitting(true);
    labeller.requests.single.complete(calculatorLabels);
    await pending;

    expect(state(), isA<LabellingIdle>());
  });

  test('no analysis starts during submission', () async {
    container.read(reportItemProvider.notifier).setSubmitting(true);

    await analyse();

    expect(labeller.requests, isEmpty);
  });

  test('accepting without a suggestion changes nothing', () {
    container.read(imageLabellingProvider.notifier).acceptSuggestion();

    expect(container.read(reportItemProvider).category, isNull);
  });
}
