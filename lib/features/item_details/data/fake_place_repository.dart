import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';

/// A fake place repository for tests.
///
/// Configure [result] or [error] before calling [findPlace].
class FakePlaceRepository implements PlaceRepository {
  FakePlaceRepository({this.result, this.error});

  PlaceLocation? result;
  Object? error;

  int calls = 0;

  @override
  Future<PlaceLocation?> findPlace(Campus campus) async {
    calls++;

    final failure = error;
    if (failure != null) throw failure;

    return result;
  }
}
