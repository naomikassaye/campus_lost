import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/core/config/app_environment_provider.dart';
import 'package:campus_lost/features/item_details/data/nominatim_place_repository.dart';
import 'package:campus_lost/features/item_details/data/services/nominatim_service.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';

final placeDioProvider = Provider<Dio>((ref) {
  final environment = ref.watch(appEnvironmentProvider);

  final dio = NominatimService.createClient(
    baseUrl: environment.placeServiceBaseUrl,
  );

  ref.onDispose(() => dio.close());

  return dio;
});

final placeRepositoryProvider = Provider<PlaceRepository>((ref) {
  return NominatimPlaceRepository(
    service: NominatimService(dio: ref.watch(placeDioProvider)),
  );
});

// Cache by campus across item screens. Only a user action retries a failure.
final placeLookupProvider = FutureProvider.family<PlaceLocation?, Campus>(
  (ref, campus) => ref.watch(placeRepositoryProvider).findPlace(campus),
  retry: (_, _) => null,
);
