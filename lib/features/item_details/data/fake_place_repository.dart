import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';

/// A fake place repository for tests.
///
/// Configure [result] or [error] before calling [findPlace].
/// Every query is recorded in [queries].
class FakePlaceRepository implements PlaceRepository {
  FakePlaceRepository({this.result, this.error});

  PlaceLocation? result;
  Object? error;
  final List<String> queries = [];

  @override
  Future<PlaceLocation?> findPlace(String query) async {
    queries.add(query);

    final failure = error;
    if (failure != null) throw failure;

    return result;
  }
}
