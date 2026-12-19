/// Data transfer object for a Nominatim search result.
class NominatimPlaceDto {
  const NominatimPlaceDto({
    required this.latitude,
    required this.longitude,
    required this.displayName,
  });

  final double latitude;
  final double longitude;
  final String displayName;

  factory NominatimPlaceDto.fromJson(Map<String, dynamic> json) {
    final latitude = double.tryParse(json['lat']?.toString() ?? '');
    final longitude = double.tryParse(json['lon']?.toString() ?? '');
    final rawDisplayName = json['display_name'];

    if (latitude == null ||
        longitude == null ||
        !latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180 ||
        rawDisplayName is! String ||
        rawDisplayName.trim().isEmpty) {
      throw const FormatException('Invalid Nominatim place data.');
    }

    return NominatimPlaceDto(
      latitude: latitude,
      longitude: longitude,
      displayName: rawDisplayName.trim(),
    );
  }
}
