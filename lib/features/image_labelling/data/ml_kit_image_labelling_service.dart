import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:path_provider/path_provider.dart';

import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';
import 'package:campus_lost/features/image_labelling/domain/image_labelling_service.dart';

const itemModelAsset = 'assets/ml/item_classifier.tflite';

const itemModelLabels = ['calculator', 'charger', 'id_card', 'key', 'other'];

Future<String> copyItemModel() async {
  final data = await rootBundle.load(itemModelAsset);
  final directory = await getApplicationSupportDirectory();
  final file = File('${directory.path}/item_classifier.tflite');
  await file.writeAsBytes(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    flush: true,
  );
  return file.path;
}

/// Google ML Kit image labelling with the app's own bundled model.
/// The photo is processed on the device.
class MlKitImageLabellingService implements ImageLabellingService {
  MlKitImageLabellingService({this._modelPath = copyItemModel});

  final Future<String> Function() _modelPath;
  Future<ImageLabeler>? _labeler;

  Future<void> _idle = Future<void>.value();
  int _latestRequest = 0;
  bool _disposed = false;

  Future<ImageLabeler> _createLabeler() async => ImageLabeler(
    options: LocalLabelerOptions(
      modelPath: await _modelPath(),
      confidenceThreshold: 0.1,
      maxCount: itemModelLabels.length,
    ),
  );

  @override
  Future<List<DetectedLabel>> labelImage(String imagePath) {
    final request = ++_latestRequest;
    final result = _idle.then((_) {
      if (_disposed || request != _latestRequest) {
        throw const LabellingException(LabellingFailure.failed);
      }
      return _label(imagePath);
    });
    _idle = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<List<DetectedLabel>> _label(String imagePath) async {
    final file = File(imagePath);
    if (!file.existsSync() || file.lengthSync() == 0) {
      throw const LabellingException(LabellingFailure.unreadableImage);
    }

    final ImageLabeler labeler;
    try {
      labeler = await (_labeler ??= _createLabeler());
    } catch (_) {
      _labeler = null;
      throw const LabellingException(LabellingFailure.unavailable);
    }

    try {
      final labels = await labeler.processImage(
        InputImage.fromFilePath(imagePath),
      );
      return [
        for (final label in labels)
          if (label.index >= 0 && label.index < itemModelLabels.length)
            DetectedLabel(
              text: itemModelLabels[label.index],
              confidence: label.confidence,
            ),
      ].where((label) => label.hasValidConfidence).toList();
    } on MissingPluginException {
      throw const LabellingException(LabellingFailure.unavailable);
    } on PlatformException catch (error) {
      throw LabellingException(
        error.code == 'InputImageConverterError'
            ? LabellingFailure.unreadableImage
            : LabellingFailure.failed,
      );
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _idle;
    final pending = _labeler;
    if (pending == null) return;
    try {
      await (await pending).close();
    } catch (_) {
      // Nothing native to release.
    }
  }
}
