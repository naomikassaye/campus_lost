/// Errors that the data layer throws and the screens can show.
///
/// Plain Dart: no Flutter, Firebase, Dio or Drift imports here.
/// Data sources convert external failures into these error types.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// A user-readable message. If empty, [describeFailure]
  /// supplies a default message for the exception type.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// A failure to communicate with a remote service.
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// A failure returned by a remote server.
class ServerException extends AppException {
  const ServerException(super.message, this.statusCode);

  final int statusCode;
}

/// The requested resource could not be found.
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// The supplied information is invalid.
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Received data could not be interpreted.
class ParseException extends AppException {
  const ParseException(super.message);
}

/// The user does not have permission to perform an operation.
class PermissionException extends AppException {
  const PermissionException(super.message);
}

/// Returns a user-readable message for an error.
///
/// Unknown errors receive a generic message to avoid exposing
/// internal implementation details to the user.
String describeFailure(Object error) {
  if (error is AppException) {
    if (error.message.trim().isNotEmpty) return error.message;

    return switch (error) {
      NetworkException() => 'No connection. Check your internet and try again.',
      ServerException() => 'The server had a problem. Try again later.',
      NotFoundException() => 'We could not find what you asked for.',
      ValidationException() => 'Some of the information is not valid.',
      ParseException() => 'We received data that we could not read.',
      PermissionException() => 'You are not allowed to do this.',
    };
  }

  return 'Something went wrong. Please try again.';
}
