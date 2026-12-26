import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';
import 'package:campus_lost/features/image_labelling/domain/image_labelling_service.dart';
import 'package:campus_lost/features/image_labelling/presentation/providers/image_labelling_provider.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

import '../../helpers/report_draft_fakes.dart';

class _FakeLabeller implements ImageLabellingService {
  final requests = <Completer<List<DetectedLabel>>>[];

  @override
  Future<List<DetectedLabel>> labelImage(String imagePath) {
    final request = Completer<List<DetectedLabel>>();
    requests.add(request);
    return request.future;
  }

  @override
  Future<void> dispose() async {}
}

class _FakePicker implements ImagePickerService {
  @override
  Future<XFile?> pickImage(ReportImageSource source) async => XFile('new.jpg');
}

const _calculator = [DetectedLabel(text: 'Calculator', confidence: 0.9)];

void main() {
  late _FakeLabeller labeller;
  late ProviderContainer container;

  ProviderContainer create({Duration timeout = const Duration(seconds: 10)}) {
    final created = ProviderContainer.test(
      overrides: [
        ...draftTestOverrides,
        imageLabellingServiceProvider.overrideWithValue(labeller),
        imagePickerServiceProvider.overrideWithValue(_FakePicker()),
        labellingTimeoutProvider.overrideWithValue(timeout),
      ],
    );
    created.listen(imageLabellingProvider, (_, _) {});
    created.listen(reportItemProvider, (_, _) {});
    return created;
  }

  setUp(() {
    labeller = _FakeLabeller();
    container = create();
  });

  LabellingState state() => container.read(imageLabellingProvider);

  Future<void> analyse([String path = 'a.jpg']) => container
      .read(imageLabellingProvider.notifier)
      .analyse(path, hasConsent: true);

  test('does not call the model without consent', () async {
    await container
        .read(imageLabellingProvider.notifier)
        .analyse('a.jpg', hasConsent: false);

    expect(labeller.requests, isEmpty);
    expect(state(), isA<LabellingIdle>());
  });

  test('suggests without changing the report category', () async {
    final pending = analyse();
    expect(state(), isA<LabellingInProgress>());

    labeller.requests.single.complete(_calculator);
    await pending;

    final result = state() as LabellingSuggested;
    expect(result.suggestion.category, ItemCategory.calculators);
    expect(container.read(reportItemProvider).category, isNull);
  });

  test('a wrong suggestion leaves the manual category alone', () async {
    container.read(reportItemProvider.notifier).setCategory(ItemCategory.keys);

    final pending = analyse();
    labeller.requests.single.complete(_calculator);
    await pending;

    expect(container.read(reportItemProvider).category, ItemCategory.keys);
  });

  test('unknown labels give no suggestion', () async {
    final pending = analyse();
    labeller.requests.single.complete(const []);
    await pending;

    expect(state(), isA<LabellingNoSuggestion>());
  });

  test('reports a refusal from the service', () async {
    final pending = analyse();
    labeller.requests.single.completeError(
      const LabellingException(LabellingFailure.unavailable),
    );
    await pending;

    expect((state() as LabellingFailed).reason, LabellingFailure.unavailable);
  });

  test('times out a slow model', () async {
    container = create(timeout: const Duration(milliseconds: 10));

    await analyse();

    expect((state() as LabellingFailed).reason, LabellingFailure.timedOut);
  });

  test('ignores a second request for the same photo', () async {
    unawaited(analyse());
    await analyse();

    expect(labeller.requests, hasLength(1));
  });

  test('ignores a late answer after cancel', () async {
    final pending = analyse();
    container.read(imageLabellingProvider.notifier).reset();
    labeller.requests.single.complete(_calculator);
    await pending;

    expect(state(), isA<LabellingIdle>());
  });

  test('ignores a late answer after the photo changes', () async {
    final pending = analyse();
    await container
        .read(reportItemProvider.notifier)
        .pickImage(ReportImageSource.gallery);
    labeller.requests.single.complete(_calculator);
    await pending;

    expect(state(), isA<LabellingIdle>());
  });
}
