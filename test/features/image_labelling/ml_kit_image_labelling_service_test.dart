import 'dart:async';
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

Future<void> _until(bool Function() ready) async {
  for (var i = 0; i < 100 && !ready(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
  expect(ready(), isTrue);
}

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

  test('drops native results with invalid confidence', () async {
    mockNative(
      (call) async => [
        {'text': '', 'confidence': double.nan, 'index': 0},
        {'text': '', 'confidence': double.infinity, 'index': 1},
        {'text': '', 'confidence': 1.5, 'index': 2},
        {'text': '', 'confidence': 0.9, 'index': 3},
      ],
    );

    final labels = await _service().labelImage(photo);

    expect(labels, const [DetectedLabel(text: 'key', confidence: 0.9)]);
  });

  test('runs one native call at a time and drops stale waiters', () async {
    final running = <Completer<Object?>>[];
    mockNative((call) {
      if (call.method != 'vision#startImageLabelDetector') {
        return Future<Object?>.value();
      }
      final native = Completer<Object?>();
      running.add(native);
      return native.future;
    });
    final service = _service();

    final first = service.labelImage(photo);
    await _until(() => running.length == 1);
    final stale = expectLater(
      service.labelImage(photo),
      _fails(LabellingFailure.failed),
    );
    final latest = service.labelImage(photo);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(running, hasLength(1));

    running[0].complete(<Object?>[]);
    await first;
    await stale;
    await _until(() => running.length == 2);
    running[1].complete(<Object?>[]);
    await latest;
  });

  test('closes only after the running call finishes', () async {
    final native = Completer<Object?>();
    mockNative((call) {
      calls.add(call.method);
      return call.method == 'vision#startImageLabelDetector'
          ? native.future
          : Future<Object?>.value();
    });
    final service = _service();

    final pending = service.labelImage(photo);
    await _until(() => calls.length == 1);
    final closed = service.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(calls, hasLength(1));

    native.complete(<Object?>[]);
    await pending;
    await closed;
    expect(calls.last, 'vision#closeImageLabelDetector');
  });
}
