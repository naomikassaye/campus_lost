import 'package:freezed_annotation/freezed_annotation.dart';

part 'place_location.freezed.dart';

/// Geographic coordinates and display name of a place.
@freezed
abstract class PlaceLocation with _$PlaceLocation {
  const factory PlaceLocation({
    required double latitude,
    required double longitude,
    required String displayName,
  }) = _PlaceLocation;
}
