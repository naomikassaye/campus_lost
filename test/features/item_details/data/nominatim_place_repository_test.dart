import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/data/nominatim_place_repository.dart';
import 'package:campus_lost/features/item_details/data/services/nominatim_service.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Dio dio;
  late NominatimService service;
  late NominatimPlaceRepository repository;

  setUp(() {
    dio = Dio();
    service = NominatimService(dio: dio);
    repository = NominatimPlaceRepository(service: service);
  });

  tearDown(() {
    dio.close();
  });

  group('NominatimPlaceRepository', () {
    test('returns a PlaceLocation for a successful search', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(
              options.queryParameters['q'],
              'Nairobi, Addis Ababa University, Addis Ababa',
            );
            expect(options.queryParameters['format'], 'jsonv2');
            expect(options.queryParameters['limit'], 1);

            handler.resolve(
              Response(
                requestOptions: options,
                data: [
                  {
                    'lat': '-1.286389',
                    'lon': '36.817223',
                    'display_name': 'Nairobi, Kenya',
                  },
                ],
              ),
            );
          },
        ),
      );

      final result = await repository.findPlace('Nairobi');

      expect(result, isA<PlaceLocation>());
      expect(result!.latitude, -1.286389);
      expect(result.longitude, 36.817223);
      expect(result.displayName, 'Nairobi, Kenya');
    });

    test('returns null when no location is found', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(Response(requestOptions: options, data: []));
          },
        ),
      );

      final result = await repository.findPlace('Unknown place');

      expect(result, isNull);
    });

    test('throws ValidationException for an empty query', () async {
      await expectLater(
        repository.findPlace('  '),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws ParseException when response is not a list', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                data: {'error': 'Unexpected response'},
              ),
            );
          },
        ),
      );

      await expectLater(
        repository.findPlace('Nairobi'),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws ParseException when result is not a map', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(requestOptions: options, data: ['invalid result']),
            );
          },
        ),
      );

      await expectLater(
        repository.findPlace('Nairobi'),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws ParseException for invalid coordinates', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                data: [
                  {
                    'lat': 'invalid',
                    'lon': '36.817223',
                    'display_name': 'Nairobi, Kenya',
                  },
                ],
              ),
            );
          },
        ),
      );

      await expectLater(
        repository.findPlace('Nairobi'),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws ParseException for non-finite coordinates', () async {
      for (final latitude in ['NaN', 'Infinity', '-Infinity']) {
        dio.interceptors.clear();

        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.resolve(
                Response(
                  requestOptions: options,
                  data: [
                    {
                      'lat': latitude,
                      'lon': '36.817223',
                      'display_name': 'Nairobi, Kenya',
                    },
                  ],
                ),
              );
            },
          ),
        );

        await expectLater(
          repository.findPlace('Nairobi'),
          throwsA(isA<ParseException>()),
        );
      }
    });

    test('throws ParseException when display_name is not a string', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                data: [
                  {'lat': '-1.286389', 'lon': '36.817223', 'display_name': 123},
                ],
              ),
            );
          },
        ),
      );

      await expectLater(
        repository.findPlace('Nairobi'),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws ParseException when display_name is empty', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                data: [
                  {
                    'lat': '-1.286389',
                    'lon': '36.817223',
                    'display_name': '   ',
                  },
                ],
              ),
            );
          },
        ),
      );

      await expectLater(
        repository.findPlace('Nairobi'),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws NetworkException when connection fails', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
            );
          },
        ),
      );

      await expectLater(
        repository.findPlace('Nairobi'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws NetworkException when receiving response times out', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.receiveTimeout,
              ),
            );
          },
        ),
      );

      await expectLater(
        repository.findPlace('Nairobi'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws NotFoundException for HTTP 404', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 404,
                  data: {'error': 'Place not found'},
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      await expectLater(
        repository.findPlace('Nairobi'),
        throwsA(
          isA<NotFoundException>().having(
            (error) => error.message,
            'message',
            'Place not found',
          ),
        ),
      );
    });

    test('throws ValidationException for HTTP 400 and 422', () async {
      for (final statusCode in [400, 422]) {
        dio.interceptors.clear();

        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  response: Response(
                    requestOptions: options,
                    statusCode: statusCode,
                    data: {'error': 'Invalid search'},
                  ),
                  type: DioExceptionType.badResponse,
                ),
              );
            },
          ),
        );

        await expectLater(
          repository.findPlace('Nairobi'),
          throwsA(isA<ValidationException>()),
        );
      }
    });

    test('throws ServerException for HTTP 500', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 500,
                  data: {'error': 'Internal server error'},
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      await expectLater(
        repository.findPlace('Nairobi'),
        throwsA(
          isA<ServerException>()
              .having((error) => error.statusCode, 'statusCode', 500)
              .having(
                (error) => error.message,
                'message',
                'Internal server error',
              ),
        ),
      );
    });
  });
}
