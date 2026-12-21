import 'dart:async';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';
import 'package:campus_lost/features/item_details/presentation/place_lookup_provider.dart';
import 'package:campus_lost/features/item_details/presentation/place_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePlaceRepository implements PlaceRepository {
  FakePlaceRepository({this.result, this.error, this.pendingResult});

  PlaceLocation? result;
  Object? error;
  Completer<PlaceLocation?>? pendingResult;

  int calls = 0;

  @override
  Future<PlaceLocation?> findPlace(String query) {
    calls++;

    final pending = pendingResult;
    if (pending != null) return pending.future;

    final failure = error;
    if (failure != null) return Future.error(failure);

    return Future.value(result);
  }
}

void main() {
  const location = 'Addis Ababa University';
  const place = PlaceLocation(
    latitude: 9.03,
    longitude: 38.76,
    displayName: 'Addis Ababa University, Ethiopia',
  );

  Widget createWidget(FakePlaceRepository repository) {
    return ProviderScope(
      overrides: [placeRepositoryProvider.overrideWith((ref) => repository)],
      child: const MaterialApp(
        home: Scaffold(body: PlaceSection(location: location)),
      ),
    );
  }

  group('PlaceSection', () {
    testWidgets('shows a loading indicator while looking up a place', (
      tester,
    ) async {
      final completer = Completer<PlaceLocation?>();
      final repository = FakePlaceRepository(pendingResult: completer);

      await tester.pumpWidget(createWidget(repository));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Map'), findsOneWidget);

      completer.complete(place);
      await tester.pumpAndSettle();

      expect(find.text(place.displayName), findsOneWidget);
    });

    testWidgets('shows an error message and Retry button', (tester) async {
      final repository = FakePlaceRepository(
        error: const NetworkException('Could not look up location.'),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      expect(find.text('Could not look up location.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('retries the lookup when Retry is pressed', (tester) async {
      final repository = FakePlaceRepository(
        error: const NetworkException('Could not look up location.'),
      );

      await tester.pumpWidget(createWidget(repository));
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
      await tester.pumpAndSettle();

      expect(find.text('No map location found.'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('shows the place details and OpenStreetMap button', (
      tester,
    ) async {
      final repository = FakePlaceRepository(result: place);

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      expect(find.text(place.displayName), findsOneWidget);
      expect(find.text('Coordinates: 9.03, 38.76'), findsOneWidget);
      expect(find.text('OpenStreetMap'), findsOneWidget);
      expect(find.byIcon(Icons.map_outlined), findsOneWidget);
    });
  });
}
