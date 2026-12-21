import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/item_details/data/nominatim_place_repository.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';

final placeRepositoryProvider = Provider<PlaceRepository>((ref) {
  return NominatimPlaceRepository();
});

final placeLookupProvider = FutureProvider.family<PlaceLocation?, String>((
  ref,
  location,
) {
  return ref.watch(placeRepositoryProvider).findPlace(location);
});
