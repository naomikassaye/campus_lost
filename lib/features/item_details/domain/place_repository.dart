import 'package:campus_lost/features/item_details/domain/place_location.dart';

/// Contract for looking up geographic locations.
abstract interface class PlaceRepository {
  /// Returns null when no matching place is found.
  /// Failures throw an AppException.
  Future<PlaceLocation?> findPlace(String query);
}
