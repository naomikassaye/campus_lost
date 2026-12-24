import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/image_labelling/data/ml_kit_image_labelling_service.dart';
import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';
import 'package:campus_lost/features/image_labelling/domain/image_labelling_service.dart';

const _channel = MethodChannel('google_mlkit_image_labeler');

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
        {'text': 'Cable', 'confidence': 0.8, 'index': 1},
      ],
    );

    final labels = await MlKitImageLabellingService().labelImage(photo);

    expect(labels, const [DetectedLabel(text: 'Cable', confidence: 0.8)]);
  });

  test('rejects a missing or empty file without calling ML Kit', () async {
    mockNative((call) async {
      calls.add(call.method);
      return <Object?>[];
    });
    final service = MlKitImageLabellingService();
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

      await expectLater(
        MlKitImageLabellingService().labelImage(photo),
        _fails(entry.value),
      );
    }
  });

  test('reports unavailable when the plugin is missing', () async {
    await expectLater(
      MlKitImageLabellingService().labelImage(photo),
      _fails(LabellingFailure.unavailable),
    );
  });

  test('closes the native labeler after use', () async {
    mockNative((call) async {
      calls.add(call.method);
      return <Object?>[];
    });
    final service = MlKitImageLabellingService();

    await service.labelImage(photo);
    await service.dispose();

    expect(calls.last, 'vision#closeImageLabelDetector');
  });
}