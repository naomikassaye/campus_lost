/// One label reported by an on-device image model.
final class DetectedLabel {
  const DetectedLabel({required this.text, required this.confidence});

  final String text;

  /// Between 0 and 1.
  final double confidence;

  bool get hasValidConfidence =>
      confidence.isFinite && confidence >= 0 && confidence <= 1;

  @override
  bool operator ==(Object other) =>
      other is DetectedLabel &&
      other.text == text &&
      other.confidence == confidence;

  @override
  int get hashCode => Object.hash(text, confidence);

  @override
  String toString() => '$text (${confidence.toStringAsFixed(2)})';
}
