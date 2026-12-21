import 'package:campus_lost/features/item_details/data/services/nominatim_service.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';

class NominatimPlaceRepository implements PlaceRepository {
  NominatimPlaceRepository({NominatimService? service})
    : _service = service ?? NominatimService();

  final NominatimService _service;

  @override
  Future<PlaceLocation?> findPlace(Campus campus) async {
    final result = await _service.lookupCampus(campus);

    if (result == null) return null;

    return PlaceLocation(
      latitude: result.latitude,
      longitude: result.longitude,
      displayName: result.displayName,
    );
  }
}
