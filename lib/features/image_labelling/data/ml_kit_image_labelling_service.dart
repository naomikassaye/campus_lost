import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';
import 'package:campus_lost/features/image_labelling/domain/image_labelling_service.dart';

class MlKitImageLabellingService implements ImageLabellingService {
  MlKitImageLabellingService({ImageLabeler? labeler})
    : _labeler =
          labeler ??
          ImageLabeler(options: ImageLabelerOptions(confidenceThreshold: 0.5));

  final ImageLabeler _labeler;
  bool _used = false;

  @override
  Future<List<DetectedLabel>> labelImage(String imagePath) async {
    final file = File(imagePath);
    if (!file.existsSync() || file.lengthSync() == 0) {
      throw const LabellingException(LabellingFailure.unreadableImage);
    }

    try {
      _used = true;
      final labels = await _labeler.processImage(
        InputImage.fromFilePath(imagePath),
      );
      return [
        for (final label in labels)
          DetectedLabel(text: label.label, confidence: label.confidence),
      ];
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
    if (!_used) return;
    try {
      await _labeler.close();
    } on MissingPluginException {
      // Nothing native to release on this platform.
    }
  }
}