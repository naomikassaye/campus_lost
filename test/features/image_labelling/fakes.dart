import 'dart:async';
import 'dart:convert';

import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';
import 'package:campus_lost/features/image_labelling/domain/image_labelling_service.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';

const calculatorLabels = [DetectedLabel(text: 'calculator', confidence: 0.95)];

class FakeLabeller implements ImageLabellingService {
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

class FakePicker implements ImagePickerService {
  int _count = 0;

  @override
  Future<XFile?> pickImage(ReportImageSource source) async => XFile.fromData(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJ'
      'AAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    ),
    path: 'photo_${_count++}.png',
  );
}
