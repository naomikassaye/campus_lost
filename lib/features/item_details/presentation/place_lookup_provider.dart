import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/item_details/data/nominatim_place_repository.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';

final placeRepositoryProvider = Provider<PlaceRepository>((ref) {
  return NominatimPlaceRepository();
});

// Cache by campus across item screens. Only a user action retries a failure.
final placeLookupProvider = FutureProvider.family<PlaceLocation?, Campus>(
  (ref, campus) => ref.watch(placeRepositoryProvider).findPlace(campus),
  retry: (_, _) => null,
);
