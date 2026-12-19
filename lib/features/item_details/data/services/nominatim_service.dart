import 'package:dio/dio.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/data/models/nominatim_place_dto.dart';

class NominatimService {
  NominatimService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://nominatim.openstreetmap.org',
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 10),
              headers: {
                'User-Agent': 'CampusLost/1.0 (campus lost and found app)',
                'Accept': 'application/json',
              },
            ),
          );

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

    if (data is String && data.trim().isNotEmpty) {
      return data;
    }

    return 'The location service returned an error.';
  }

  Future<NominatimPlaceDto?> searchPlace(String query) async {
    if (query.trim().isEmpty) {
      throw const ValidationException('Search location cannot be empty.');
    }

    await _waitForRateLimit();

    try {
      final response = await _dio.get<List<dynamic>>(
        '/search',
        queryParameters: {
          'q': '${query.trim()}, Addis Ababa University, Addis Ababa',
          'format': 'jsonv2',
          'limit': 1,
        },
      );

      final data = response.data;

      if (data == null) {
        throw const ParseException('Invalid location response.');
      }

      if (data.isEmpty) return null;

      final firstResult = data.first;

      if (firstResult is! Map) {
        throw const ParseException('Invalid location response.');
      }

      try {
        return NominatimPlaceDto.fromJson(
          Map<String, dynamic>.from(firstResult),
        );
      } on FormatException {
        throw const ParseException('Invalid location coordinates.');
      }
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionError) {
        throw const NetworkException(
          'Unable to connect to the location service.',
        );
      }

      final statusCode = error.response?.statusCode;
      final message = _errorMessage(error);

      if (statusCode == 404) {
        throw NotFoundException(message);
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
