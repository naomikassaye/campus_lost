import 'package:campus_lost/features/image_labelling/domain/detected_label.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

/// Lowest confidence that may produce a suggestion.
const double minSuggestionConfidence = 0.8;

const Map<String, ItemCategory> labelCategories = {
  'key': ItemCategory.keys,
  'calculator': ItemCategory.calculators,
  'charger': ItemCategory.chargers,
  'id_card': ItemCategory.ids,
};

final class CategorySuggestion {
  const CategorySuggestion({required this.category, required this.label});

  final ItemCategory category;

  final DetectedLabel label;
}

/// Returns the most confident mapped label, or null when nothing qualifies.
CategorySuggestion? suggestCategory(List<DetectedLabel> labels) {
  CategorySuggestion? best;

  for (final label in labels) {
    final category = labelCategories[label.text.trim().toLowerCase()];
    if (category == null ||
        !label.hasValidConfidence ||
        label.confidence < minSuggestionConfidence) {
      continue;
    }
    if (best == null || label.confidence > best.label.confidence) {
      best = CategorySuggestion(category: category, label: label);
    }
  }

  return best;
}
