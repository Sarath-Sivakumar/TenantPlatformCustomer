/// Base exception type for predictable error handling across data and
/// application layers.
sealed class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

final class NetworkException extends AppException {
  const NetworkException(super.message, {super.code, super.cause});
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException(
    super.message, {
    super.code = 'UNAUTHORIZED',
    super.cause,
  });
}

final class ValidationException extends AppException {
  const ValidationException(
    super.message, {
    super.code = 'VALIDATION_ERROR',
    super.cause,
  });
}

final class ConflictException extends AppException {
  const ConflictException(
    super.message, {
    super.code = 'CONFLICT',
    super.cause,
  });
}

final class ServerException extends AppException {
  const ServerException(
    super.message, {
    super.code = 'SERVER_ERROR',
    super.cause,
  });
}

final class UnknownException extends AppException {
  const UnknownException(
    super.message, {
    super.code = 'UNKNOWN_ERROR',
    super.cause,
  });
}
