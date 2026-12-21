import 'package:campus_lost/features/item_details/domain/place_location.dart';

/// Contract for looking up the public university campus location.
abstract interface class PlaceRepository {
  /// Returns the general university campus location.
  ///
  /// No user-provided information is accepted or transmitted.
  /// Returns null when no matching place is found.
  /// Failures throw an AppException.
  Future<PlaceLocation?> findPlace();
}
