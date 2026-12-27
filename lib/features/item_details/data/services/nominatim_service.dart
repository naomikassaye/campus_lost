import 'package:dio/dio.dart';

import 'package:campus_lost/core/config/app_environment.dart';
import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/data/models/nominatim_place_dto.dart';
import 'package:campus_lost/features/item_details/data/services/place_service_url.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';

typedef ServiceUrlSource = Future<Object?> Function();

class NominatimService {
  NominatimService({
    Dio? dio,
    String baseUrl = AppEnvironment.productionPlaceServiceBaseUrl,
    this.serviceUrlSource,
    this.sourceTimeout = const Duration(seconds: 5),
  }) : _dio = dio ?? createClient(baseUrl: baseUrl);

  final ServiceUrlSource? serviceUrlSource;
  final Duration sourceTimeout;

  Future<String> _lookupPath() async {
    final read = serviceUrlSource;
    if (read == null) return '/lookup';

    final Object? value;
    try {
      value = await read().timeout(sourceTimeout);
    } catch (_) {
      throw const NetworkException(
        'Could not confirm the map service. Check your connection and retry.',
      );
    }

    final uri = parsePlaceServiceUrl(value);
    if (uri == null) {
      throw const ValidationException(
        'The map service is unavailable right now. Try again later.',
      );
    }

    return '${uri.toString().replaceFirst(RegExp(r'/+$'), '')}/lookup';
  }

  static Dio createClient({required String baseUrl}) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'User-Agent':
              'CampusLost/1.0 (+https://github.com/naomikassaye/campus_lost)',
          'Accept': 'application/json',
        },
      ),
    );
  }

  // Public OpenStreetMap reference points (© OpenStreetMap contributors).
  // The response supplies the name and coordinates for the selected campus.
  static String _osmId(Campus campus) => switch (campus) {
    Campus.science => 'W798392118', // College of Natural Sciences
    Campus.technology => 'W1022621905', // AAiT building
    Campus.main => 'W44049500', // Faculty of Social Science
  };

  final Dio _dio;

  // Ensures requests are started at least one second apart.
  Future<void> _rateLimitQueue = Future<void>.value();
  DateTime? _lastRequestAt;

  Future<void> _waitForRateLimit() {
    final scheduledRequest = _rateLimitQueue.then((_) async {
      final lastRequest = _lastRequestAt;

      if (lastRequest != null) {
        const minimumInterval = Duration(seconds: 1);
        final elapsed = DateTime.now().difference(lastRequest);
        final remaining = minimumInterval - elapsed;

        if (remaining > Duration.zero) {
          await Future<void>.delayed(remaining);
        }
      }

      _lastRequestAt = DateTime.now();
    });

    _rateLimitQueue = scheduledRequest;
    return scheduledRequest;
  }

  String _errorMessage(DioException error) {
    final data = error.response?.data;

    if (data is Map) {
      final message = data['error'] ?? data['message'];

      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
    }

    return 'The location service returned an error.';
  }

  NominatimPlaceDto? _parseResponse(dynamic data) {
    if (data is! List) {
      throw const ParseException('Invalid location response structure.');
    }

    if (data.isEmpty) return null;

    final firstResult = data.first;

    if (firstResult is! Map) {
      throw const ParseException('Invalid location response structure.');
    }

    try {
      final json = Map<String, dynamic>.from(firstResult);

      return NominatimPlaceDto.fromJson(json);
    } on FormatException {
      throw const ParseException('Invalid location data.');
    } on TypeError {
      throw const ParseException('Invalid location response structure.');
    }
  }

  Future<NominatimPlaceDto?> lookupCampus(Campus campus) async {
    final path = await _lookupPath();
    await _waitForRateLimit();

    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: {'osm_ids': _osmId(campus), 'format': 'jsonv2'},
        options: Options(followRedirects: serviceUrlSource == null),
      );

      return _parseResponse(response.data);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        throw const NetworkException(
          'The location service took too long to respond.',
        );
      }

      if (error.type == DioExceptionType.connectionError) {
        throw const NetworkException(
          'Unable to connect to the location service.',
        );
      }

      if (error.error is FormatException) {
        throw const ParseException('Invalid location data.');
      }

      final statusCode = error.response?.statusCode;
      final message = _errorMessage(error);

      if (statusCode == 404) {
        throw NotFoundException(message);
      }

      if (statusCode == 429) {
        throw const ServerException(
          'The location service is busy. Wait a moment and try again.',
          429,
        );
      }

      if (statusCode == 400 || statusCode == 422) {
        throw ValidationException(message);
      }

      if (statusCode != null) {
        throw ServerException(message, statusCode);
      }

      throw const NetworkException('Location search failed.');
    }
  }
}
