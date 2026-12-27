import 'dart:async';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';
import 'package:campus_lost/features/item_details/presentation/place_lookup_provider.dart';
import 'package:campus_lost/features/item_details/presentation/place_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';

class FakePlaceRepository implements PlaceRepository {
  FakePlaceRepository({this.result, this.error, this.pendingResult});

  PlaceLocation? result;
  Object? error;
  Completer<PlaceLocation?>? pendingResult;

  final requests = <Campus>[];
  int get calls => requests.length;

  @override
  Future<PlaceLocation?> findPlace(Campus campus) {
    requests.add(campus);

    final pending = pendingResult;
    if (pending != null) return pending.future;

    final failure = error;
    if (failure != null) return Future.error(failure);

    return Future.value(result);
  }
}

void main() {
  const defaultLocation = '4 Kilo';
  const place = PlaceLocation(
    latitude: 9.03,
    longitude: 38.76,
    displayName: 'Addis Ababa University, Ethiopia',
  );

  Widget createWidget(
    FakePlaceRepository repository, {
    String location = defaultLocation,
    MapUrlLauncher? launcher,
  }) {
    return ProviderScope(
      overrides: [placeRepositoryProvider.overrideWith((ref) => repository)],
      child: MaterialApp(
        home: Scaffold(
          body: PlaceSection(location: location, launcher: launcher),
        ),
      ),
    );
  }

  group('PlaceSection', () {
    test('recognizes aliases with case and whitespace differences', () {
      expect(Campus.fromLocation('  ARAT   KILO '), Campus.science);
      expect(Campus.fromLocation('4 Kilo Campus'), Campus.science);
      expect(Campus.fromLocation('AAiT'), Campus.technology);
      expect(Campus.fromLocation('5 Kilo (AAiT)'), Campus.technology);
      expect(Campus.fromLocation('Sidist Kilo'), Campus.main);
      expect(Campus.fromLocation('6 Kilo Main Campus'), Campus.main);
    });

    testWidgets('unsupported or private text never triggers lookup', (
      tester,
    ) async {
      final repository = FakePlaceRepository(result: place);
      for (final input in [
        'Private dormitory room 402',
        '4 Kilo, dorm 402',
        'unknown',
        '',
      ]) {
        await tester.pumpWidget(createWidget(repository, location: input));
        await tester.pumpAndSettle();
        expect(find.text('Find campus on map'), findsNothing);
        expect(
          find.text('Campus map unavailable for this location.'),
          findsOneWidget,
        );
      }
      expect(repository.calls, 0);
    });

    testWidgets('changing campus waits for a tap and uses a separate result', (
      tester,
    ) async {
      final repository = FakePlaceRepository(result: place);
      await tester.pumpWidget(createWidget(repository));
      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();
      expect(find.text(place.displayName), findsOneWidget);

      repository.result = const PlaceLocation(
        latitude: 9.04,
        longitude: 38.76,
        displayName: 'AAiT',
      );
      await tester.pumpWidget(createWidget(repository, location: '5 Kilo'));
      await tester.pumpAndSettle();
      expect(find.text(place.displayName), findsNothing);
      expect(repository.requests, [Campus.science]);
      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();
      expect(repository.requests, [Campus.science, Campus.technology]);
      expect(find.text('AAiT'), findsOneWidget);
    });

    testWidgets('does not look up a location automatically', (tester) async {
      final repository = FakePlaceRepository(result: place);

      await tester.pumpWidget(createWidget(repository));

      expect(repository.calls, 0);
      expect(find.text('Find campus on map'), findsOneWidget);
      expect(find.textContaining('4 Kilo'), findsOneWidget);
    });

    testWidgets('starts lookup only after the user requests it', (
      tester,
    ) async {
      final completer = Completer<PlaceLocation?>();
      final repository = FakePlaceRepository(pendingResult: completer);

      await tester.pumpWidget(createWidget(repository));

      await tester.tap(find.text('Find campus on map'));
      await tester.pump();

      expect(repository.calls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(place);
      await tester.pumpAndSettle();

      expect(find.text(place.displayName), findsOneWidget);
    });

    testWidgets('shows an error message and Retry button', (tester) async {
      final repository = FakePlaceRepository(
        error: const NetworkException('Could not look up location.'),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();

      expect(find.text('Could not look up location.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('retries the lookup when Retry is pressed', (tester) async {
      final repository = FakePlaceRepository(
        error: const NetworkException('Could not look up location.'),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();

      final callsBeforeRetry = repository.calls;

      repository.error = null;
      repository.result = place;

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(repository.calls, greaterThan(callsBeforeRetry));
      expect(find.text(place.displayName), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('shows a message when no matching place is found', (
      tester,
    ) async {
      final repository = FakePlaceRepository(result: null);

      await tester.pumpWidget(createWidget(repository));
      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();

      expect(find.text('No map location found.'), findsOneWidget);
    });

    testWidgets('an empty result can be retried', (tester) async {
      final repository = FakePlaceRepository(result: null);

      await tester.pumpWidget(createWidget(repository));
      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();

      repository.result = place;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(repository.calls, 2);
      expect(find.text(place.displayName), findsOneWidget);
    });

    testWidgets('shows place details and OSM attribution', (tester) async {
      final repository = FakePlaceRepository(result: place);

      await tester.pumpWidget(createWidget(repository));

      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);

      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();

      expect(find.text(place.displayName), findsOneWidget);
      expect(find.text('Coordinates: 9.03, 38.76'), findsOneWidget);
      expect(find.text('OpenStreetMap'), findsOneWidget);
      expect(find.byIcon(Icons.map_outlined), findsOneWidget);
    });

    testWidgets('opens the correct OpenStreetMap URL', (tester) async {
      final repository = FakePlaceRepository(result: place);
      Uri? launchedUri;
      LaunchMode? launchedMode;

      Future<bool> fakeLauncher(Uri uri, LaunchMode mode) async {
        launchedUri = uri;
        launchedMode = mode;
        return true;
      }

      await tester.pumpWidget(createWidget(repository, launcher: fakeLauncher));

      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenStreetMap'));
      await tester.pumpAndSettle();

      expect(
        launchedUri.toString(),
        'https://www.openstreetmap.org/?mlat=9.03&mlon=38.76'
        '#map=18/9.03/38.76',
      );
      expect(launchedMode, LaunchMode.externalApplication);
    });

    testWidgets('shows an error when map launch returns false', (tester) async {
      final repository = FakePlaceRepository(result: place);

      Future<bool> fakeLauncher(Uri uri, LaunchMode mode) async => false;

      await tester.pumpWidget(createWidget(repository, launcher: fakeLauncher));

      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenStreetMap'));
      await tester.pumpAndSettle();

      expect(find.text('Could not open the map.'), findsOneWidget);
    });

    testWidgets('shows an error when map launch throws an exception', (
      tester,
    ) async {
      final repository = FakePlaceRepository(result: place);

      Future<bool> fakeLauncher(Uri uri, LaunchMode mode) async {
        throw Exception('Platform launch failure');
      }

      await tester.pumpWidget(createWidget(repository, launcher: fakeLauncher));

      await tester.tap(find.text('Find campus on map'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenStreetMap'));
      await tester.pumpAndSettle();

      expect(find.text('Could not open the map.'), findsOneWidget);
    });
  });
}
