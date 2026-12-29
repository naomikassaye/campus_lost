import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/image_labelling/domain/category_suggestion.dart';
import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

DetectedLabel _label(String text, double confidence) =>
    DetectedLabel(text: text, confidence: confidence);

void main() {
  test('every category except Other has a mapped label', () {
    expect(
      labelCategories.values.toSet(),
      ItemCategory.values
          .where((category) => category != ItemCategory.other)
          .toSet(),
    );
  });

  test('picks the most confident mapped label, ignoring case', () {
    final result = suggestCategory([
      _label('other', 0.99),
      _label('charger', 0.85),
      _label('Calculator', 0.9),
    ]);

    expect(result?.category, ItemCategory.calculators);
  });

  test('accepts a label exactly at the threshold', () {
    final result = suggestCategory([_label('Key', minSuggestionConfidence)]);

    expect(result?.category, ItemCategory.keys);
  });

  test('gives nothing for empty, unknown, partial or weak labels', () {
    expect(suggestCategory(const []), isNull);
    expect(suggestCategory([_label('other', 0.99)]), isNull);
    expect(suggestCategory([_label('Keyboard', 0.99)]), isNull);
    expect(suggestCategory([_label('key', 0.79)]), isNull);
  });

  test('ignores confidence values that are not between 0 and 1', () {
    final invalid = [
      double.nan,
      double.infinity,
      double.negativeInfinity,
      -0.1,
      1.1,
    ];

    for (final confidence in invalid) {
      expect(suggestCategory([_label('key', confidence)]), isNull);
    }

    final result = suggestCategory([
      _label('key', double.nan),
      _label('charger', 1),
    ]);
    expect(result?.category, ItemCategory.chargers);
  });
}
