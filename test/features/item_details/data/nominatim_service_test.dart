import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/data/services/nominatim_service.dart';
import 'package:campus_lost/features/item_details/data/services/place_service_url.dart';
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

  group('configured service address', () {
    NominatimService service(ServiceUrlSource source) => NominatimService(
      dio: dio,
      serviceUrlSource: source,
      sourceTimeout: const Duration(milliseconds: 50),
    );

    test('is used, without following redirects', () async {
      respondEmpty();

      await service(() async => 'https://other.example.org/geo/')
          .lookupCampus(Campus.main);

      final request = requests.single;
      expect(request.uri.host, 'other.example.org');
      expect(request.uri.path, '/geo/lookup');
      expect(request.followRedirects, isFalse);
    });

    final unreadable = <String, ServiceUrlSource>{
      'a failed read': () async => throw StateError('offline'),
      'a slow read': () => Future.delayed(const Duration(seconds: 1)),
    };

    for (final entry in unreadable.entries) {
      test('${entry.key} sends no request', () async {
        respondEmpty();

        await expectLater(
          service(entry.value).lookupCampus(Campus.main),
          throwsA(isA<NetworkException>()),
        );
        expect(requests, isEmpty);
      });
    }

    for (final value in <Object?>[null, 5, '', 'http://other.example.org']) {
      test('the value "$value" sends no request', () async {
        respondEmpty();

        await expectLater(
          service(() async => value).lookupCampus(Campus.main),
          throwsA(isA<ValidationException>()),
        );
        expect(requests, isEmpty);
      });
    }

    test('is read again for every request', () async {
      respondEmpty();
      var address = 'https://first.example.org';
      final switching = service(() async => address);

      await switching.lookupCampus(Campus.main);
      address = '';
      await expectLater(
        switching.lookupCampus(Campus.main),
        throwsA(isA<ValidationException>()),
      );

      expect(requests.single.uri.host, 'first.example.org');
    });
  });

  group('parsePlaceServiceUrl', () {
    for (final url in [
      'https://nominatim.openstreetmap.org',
      'https://geo.example.org:8443/nominatim',
    ]) {
      test('accepts $url', () {
        expect(parsePlaceServiceUrl(url), isNotNull);
      });
    }

    for (final url in [
      'http://geo.example.org',
      'https://user:pass@geo.example.org',
      'https://geo.example.org?key=1',
      'https://geo.example.org#part',
      'https://localhost',
      'https://LOCALHOST.',
      'https://api.localhost',
      'https://intranet',
      'https://printer.local',
      'https://db.internal',
      'https://router.lan',
      'https://nas.home.arpa',
      'https://127.0.0.1',
      'https://127.1',
      'https://2130706433',
      'https://0x7f000001',
      'https://0.0.0.0',
      'https://10.0.2.2',
      'https://172.16.0.1',
      'https://192.168.1.10',
      'https://169.254.169.254',
      'https://8.8.8.8',
      'https://[::1]',
      'https://[fd00::1]',
      'https://[fe80::1]',
      'https://[::ffff:127.0.0.1]',
    ]) {
      test('rejects $url', () {
        expect(parsePlaceServiceUrl(url), isNull);
      });
    }
  });
}
