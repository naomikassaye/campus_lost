import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/image_labelling/data/ml_kit_image_labelling_service.dart';

void main() {
  test('app class order matches the training notebook', () {
    final notebook = jsonDecode(
      File('tool/training/train_item_classifier.ipynb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final code = [
      for (final cell in notebook['cells'] as List)
        ((cell as Map)['source'] is List)
            ? (cell['source'] as List).join()
            : cell['source'] as String,
    ].join('\n');
    final classes = RegExp(r'CLASSES = \[(.*?)\]').firstMatch(code)!.group(1)!;

    expect([
      for (final name in classes.split(',')) name.trim().replaceAll("'", ''),
    ], itemModelLabels);
  });
}
