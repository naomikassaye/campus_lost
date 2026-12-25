import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';

enum LabellingFailure { unreadableImage, unavailable, timedOut, failed }

class LabellingException implements Exception {
  const LabellingException(this.reason);

  final LabellingFailure reason;

  @override
  String toString() => 'LabellingException: ${reason.name}';
}

/// Labels a photo that is stored on this device.
abstract interface class ImageLabellingService {
  /// Throws [LabellingException] when the photo cannot be labelled.
  Future<List<DetectedLabel>> labelImage(String imagePath);

  Future<void> dispose();
}
