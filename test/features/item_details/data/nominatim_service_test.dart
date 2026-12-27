import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/data/services/nominatim_service.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Dio dio;
  late List<RequestOptions> requests;

  setUp(() {
    dio = NominatimService.createClient(baseUrl: 'https://places.test');
    requests = [];
  });

  tearDown(() => dio.close());

  void respond(void Function(RequestOptions, RequestInterceptorHandler) reply) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          reply(options, handler);
        },
      ),
    );
  }

  void respondEmpty() => respond(
    (options, handler) =>
        handler.resolve(Response(requestOptions: options, data: [])),
  );

  Future<Object?> lookup() =>
      NominatimService(dio: dio).lookupCampus(Campus.main);

  test('the request carries only the public ID and app identity', () async {
    respondEmpty();

    await lookup();

    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.data, isNull);
    expect(
      request.uri.toString(),
      'https://places.test/lookup?osm_ids=W44049500&format=jsonv2',
    );
    expect(request.headers['User-Agent'], startsWith('CampusLost/'));
    expect(request.headers.containsKey('Authorization'), isFalse);
  });

  for (final type in [
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
  ]) {
    test('${type.name} says the service took too long', () async {
      respond(
        (options, handler) =>
            handler.reject(DioException(requestOptions: options, type: type)),
      );

      await expectLater(
        lookup(),
        throwsA(
          isA<NetworkException>().having(
            (e) => e.message,
            'message',
            contains('too long'),
          ),
        ),
      );
    });
  }

  test('a body that cannot be decoded is a ParseException', () async {
    respond(
      (options, handler) => handler.reject(
        DioException(
          requestOptions: options,
          error: const FormatException('bad JSON'),
        ),
      ),
    );

    await expectLater(lookup(), throwsA(isA<ParseException>()));
  });

  test('HTTP 429 asks the user to wait', () async {
    respond(
      (options, handler) => handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: options, statusCode: 429),
        ),
      ),
    );

    await expectLater(
      lookup(),
      throwsA(
        isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 429)
            .having((e) => e.message, 'message', contains('busy')),
      ),
    );
  });
}
