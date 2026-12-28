import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/data/nominatim_place_repository.dart';
import 'package:campus_lost/features/item_details/data/services/nominatim_service.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Server {
  _Server(this.process, this.baseUrl);

  final Process process;
  final String baseUrl;

  static Future<_Server> start(String mode) async {
    final process = await Process.start('node', [
      'tool/campus_rest_server/server.mjs',
      '--port=0',
      '--mode=$mode',
    ]);
    unawaited(process.stderr.drain<void>());
    final ready = Completer<String>();
    process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          final url = RegExp(r'http://127\.0\.0\.1:\d+').stringMatch(line);
          if (url != null && !ready.isCompleted) ready.complete(url);
        });
    try {
      final url = await ready.future.timeout(const Duration(seconds: 20));
      return _Server(process, url);
    } catch (_) {
      process.kill();
      rethrow;
    }
  }

  Future<void> stop() async {
    process.kill();
    await process.exitCode;
  }
}

Future<PlaceLocation?> _lookup(
  String baseUrl, {
  Duration? receiveTimeout,
}) async {
  final dio = NominatimService.createClient(baseUrl: baseUrl);
  if (receiveTimeout != null) dio.options.receiveTimeout = receiveTimeout;
  try {
    final repository = NominatimPlaceRepository(
      service: NominatimService(dio: dio),
    );
    return await repository.findPlace(Campus.main);
  } finally {
    dio.close(force: true);
  }
}

Future<void> _withServer(
  String mode,
  Future<void> Function(String baseUrl) run,
) async {
  final server = await _Server.start(mode);
  try {
    await run(server.baseUrl);
  } finally {
    await server.stop();
  }
}

void main() {
  test('ok: reads a campus from the local server', () {
    return _withServer('ok', (url) async {
      final place = await _lookup(url);
      expect(place!.displayName, startsWith('[TEST] 6 Kilo'));
      expect(place.latitude, 9.0464);
      expect(place.longitude, 38.75865);
    });
  });

  test('empty: returns null', () {
    return _withServer('empty', (url) async {
      expect(await _lookup(url), isNull);
    });
  });

  for (final entry in {'error': 500, 'busy': 429}.entries) {
    test('${entry.key}: maps HTTP ${entry.value}', () {
      return _withServer(entry.key, (url) async {
        await expectLater(
          _lookup(url),
          throwsA(
            isA<ServerException>().having(
              (e) => e.statusCode,
              'statusCode',
              entry.value,
            ),
          ),
        );
      });
    });
  }

  test('malformed: throws ParseException', () {
    return _withServer('malformed', (url) async {
      await expectLater(_lookup(url), throwsA(isA<ParseException>()));
    });
  });

  test('slow: times out', () {
    return _withServer('slow', (url) async {
      await expectLater(
        _lookup(url, receiveTimeout: const Duration(milliseconds: 300)),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  test('stopped server: throws NetworkException', () async {
    final server = await _Server.start('ok');
    await server.stop();

    await expectLater(
      _lookup(server.baseUrl),
      throwsA(isA<NetworkException>()),
    );
  });
}
