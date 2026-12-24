import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/image_labelling/data/ml_kit_image_labelling_service.dart';
import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';
import 'package:campus_lost/features/image_labelling/domain/image_labelling_service.dart';

const _channel = MethodChannel('google_mlkit_image_labeler');

MlKitImageLabellingService _service() =>
    MlKitImageLabellingService(modelPath: () async => 'model.tflite');

Matcher _fails(LabellingFailure reason) => throwsA(
  isA<LabellingException>().having((e) => e.reason, 'reason', reason),
);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late String photo;
  late List<String> calls;

  void mockNative(Future<Object?> Function(MethodCall call)? handler) {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, handler);
  }

  setUp(() {
    directory = Directory.systemTemp.createTempSync('labelling');
    photo = '${directory.path}/photo.jpg';
    File(photo).writeAsBytesSync([1, 2, 3]);
    calls = [];
  });

  tearDown(() {
    mockNative(null);
    directory.deleteSync(recursive: true);
  });

  test('maps native labels', () async {
    mockNative(
      (call) async => [
        {'text': '', 'confidence': 0.9, 'index': 3},
      ],
    );

    final labels = await _service().labelImage(photo);

    expect(labels, const [DetectedLabel(text: 'key', confidence: 0.9)]);
  });

  test('rejects a missing or empty file without calling ML Kit', () async {
    mockNative((call) async {
      calls.add(call.method);
      return <Object?>[];
    });
    final service = _service();
    final empty = File('${directory.path}/empty.jpg')..createSync();

    await expectLater(
      service.labelImage('${directory.path}/none.jpg'),
      _fails(LabellingFailure.unreadableImage),
    );
    await expectLater(
      service.labelImage(empty.path),
      _fails(LabellingFailure.unreadableImage),
    );
    await service.dispose();

    expect(calls, isEmpty);
  });

  test('maps native errors to failure reasons', () async {
    final cases = {
      'InputImageConverterError': LabellingFailure.unreadableImage,
      'ImageLabelDetectorError': LabellingFailure.failed,
    };

    for (final entry in cases.entries) {
      mockNative((call) async => throw PlatformException(code: entry.key));

      await expectLater(_service().labelImage(photo), _fails(entry.value));
    }
  });

  test('reports unavailable when the plugin is missing', () async {
    await expectLater(
      _service().labelImage(photo),
      _fails(LabellingFailure.unavailable),
    );
  });

  test('reports unavailable when the model cannot be loaded', () async {
    final service = MlKitImageLabellingService(
      modelPath: () async => throw StateError('missing model'),
    );

    await expectLater(
      service.labelImage(photo),
      _fails(LabellingFailure.unavailable),
    );
  });

  test('closes the native labeler after use', () async {
    mockNative((call) async {
      calls.add(call.method);
      return <Object?>[];
    });
    final service = _service();

    await service.labelImage(photo);
    await service.dispose();

    expect(calls.last, 'vision#closeImageLabelDetector');
  });
}
