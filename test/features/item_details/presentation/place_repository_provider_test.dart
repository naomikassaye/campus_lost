import 'package:campus_lost/core/config/app_environment.dart';
import 'package:campus_lost/core/config/app_environment_provider.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';
import 'package:campus_lost/features/item_details/presentation/place_lookup_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  group('Place repository environment wiring', () {
    for (final environment in AppEnvironment.values) {
      test('${environment.name} uses the correct REST endpoint', () async {
        final container = ProviderContainer.test(
          overrides: [appEnvironmentProvider.overrideWithValue(environment)],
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
