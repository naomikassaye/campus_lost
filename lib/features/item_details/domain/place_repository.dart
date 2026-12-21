import 'package:campus_lost/features/item_details/domain/place_location.dart';

/// Only these public campuses can reach the external lookup service.
enum Campus {
  science('4 Kilo'),
  technology('5 Kilo (AAiT)'),
  main('6 Kilo');

  const Campus(this.label);
  final String label;

  /// Match the whole field locally. Never forward free text or partial matches.
  static Campus? fromLocation(String location) {
    final name = location.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    return switch (name) {
      '4 kilo' ||
      '4kilo' ||
      '4 kilo campus' ||
      'arat kilo' ||
      'arat kilo campus' ||
      'science campus' => Campus.science,
      '5 kilo' ||
      '5kilo' ||
      '5 kilo campus' ||
      'amist kilo' ||
      'amest kilo' ||
      '5 kilo (aait)' ||
      'aait' => Campus.technology,
      '6 kilo' ||
      '6kilo' ||
      '6 kilo campus' ||
      '6 kilo main campus' ||
      'sidist kilo' ||
      'sidest kilo' ||
      'main campus' => Campus.main,
      _ => null,
    };
  }
}

abstract interface class PlaceRepository {
  /// Returns a public campus reference point, or null if none is available.
  Future<PlaceLocation?> findPlace(Campus campus);
}
