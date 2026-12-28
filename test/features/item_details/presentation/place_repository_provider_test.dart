// Firestore classes are mocked to check the read options.
// ignore_for_file: subtype_of_sealed_class
import 'package:campus_lost/core/config/app_environment.dart';
import 'package:campus_lost/core/config/app_environment_provider.dart';
import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/firebase/firebase_enabled_provider.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';
import 'package:campus_lost/features/item_details/presentation/place_lookup_provider.dart';
import 'package:campus_lost/features/item_details/presentation/place_section.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

class _MockDocument extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

class _MockSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => registerFallbackValue(const GetOptions()));

  test('repeated lookups of one campus send one request', () async {
    final container = ProviderContainer.test(
      overrides: [
        appEnvironmentProvider.overrideWithValue(AppEnvironment.development),
      ],
    );
    var requests = 0;
    container
        .read(placeDioProvider)
        .interceptors
        .add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests++;
              handler.resolve(Response(requestOptions: options, data: []));
            },
          ),
        );

    await container.read(placeLookupProvider(Campus.science).future);
    await container.read(placeLookupProvider(Campus.science).future);

    expect(requests, 1);
  });

  test('production reads the address from the server only', () async {
    final firestore = _MockFirestore();
    final document = _MockDocument();
    final snapshot = _MockSnapshot();
    when(() => firestore.doc('config/placeService')).thenReturn(document);
    when(() => document.get(any())).thenAnswer((_) async => snapshot);
    when(snapshot.data).thenReturn({'baseUrl': 'https://geo.example.org'});

    final container = ProviderContainer.test(
      overrides: [
        appEnvironmentProvider.overrideWithValue(AppEnvironment.production),
        firebaseEnabledProvider.overrideWithValue(true),
        firestoreProvider.overrideWithValue(firestore),
      ],
    );

    final read = container.read(placeServiceUrlSourceProvider)!;

    expect(await read(), 'https://geo.example.org');
    final options =
        verify(() => document.get(captureAny())).captured.single as GetOptions;
    expect(options.source, Source.server);
  });

  test('production without a configuration source sends nothing', () async {
    final container = ProviderContainer.test(
      overrides: [
        appEnvironmentProvider.overrideWithValue(AppEnvironment.production),
        firebaseEnabledProvider.overrideWithValue(false),
      ],
    );
    var requests = 0;
    container
        .read(placeDioProvider)
        .interceptors
        .add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests++;
              handler.resolve(Response(requestOptions: options, data: []));
            },
          ),
        );

    await expectLater(
      container.read(placeRepositoryProvider).findPlace(Campus.science),
      throwsA(isA<ValidationException>()),
    );
    expect(requests, 0);
  });

  testWidgets('a configuration failure shows an error that Retry clears', (
    tester,
  ) async {
    var online = false;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) =>
              handler.resolve(Response(requestOptions: options, data: [])),
        ),
      );
    addTearDown(dio.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appEnvironmentProvider.overrideWithValue(AppEnvironment.production),
          placeDioProvider.overrideWithValue(dio),
          placeServiceUrlSourceProvider.overrideWithValue(() async {
            if (!online) throw StateError('offline');
            return 'https://geo.example.org';
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(body: PlaceSection(location: '4 Kilo')),
        ),
      ),
    );
    await tester.tap(find.text('Find campus on map'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not confirm'), findsOneWidget);

    online = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No map location found.'), findsOneWidget);
  });

  group('Place repository environment wiring', () {
    for (final environment in AppEnvironment.values) {
      test('${environment.name} uses the correct REST endpoint', () async {
        final container = ProviderContainer.test(
          overrides: [
            appEnvironmentProvider.overrideWithValue(environment),
            if (environment == AppEnvironment.production)
              placeServiceUrlSourceProvider.overrideWithValue(
                () async => 'https://nominatim.openstreetmap.org',
              ),
          ],
        );

        final dio = container.read(placeDioProvider);
        final requests = <RequestOptions>[];

        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);

              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: [
                    {
                      'lat': '9.03',
                      'lon': '38.76',
                      'display_name': 'Test campus',
                    },
                  ],
                ),
              );
            },
          ),
        );

        final repository = container.read(placeRepositoryProvider);
        final result = await repository.findPlace(Campus.science);

        expect(requests, hasLength(1));

        final uri = requests.single.uri;

        if (environment == AppEnvironment.development) {
          expect(uri.scheme, 'http');
          expect(uri.host, AppEnvironment.emulatorHost);
          expect(uri.port, 8787);
        } else {
          expect(uri.scheme, 'https');
          expect(uri.host, 'nominatim.openstreetmap.org');
          expect(uri.port, 443);
        }

        expect(uri.path, '/lookup');

        expect(uri.queryParameters, {
          'osm_ids': 'W798392118',
          'format': 'jsonv2',
        });

        expect(result, isNotNull);
        expect(result!.displayName, 'Test campus');
      });
    }
  });
}
