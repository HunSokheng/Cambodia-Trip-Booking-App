/// The single error hierarchy used across layers.
///
/// Data sources throw (or map platform errors to) an [AppException]
/// subtype. The presentation layer maps each subtype to a localized message
/// (see `core/errors/error_messages.dart`). Messages here are for logs only
/// and must never contain personal data.
sealed class AppException implements Exception {
  const AppException(this.debugMessage, [this.cause]);

  final String debugMessage;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $debugMessage';
}

/// No connection, timeout or server unreachable.
final class NetworkException extends AppException {
  const NetworkException(super.debugMessage, [super.cause]);
}

/// The server answered with an error status.
final class ServerException extends AppException {
  const ServerException(String debugMessage, {this.statusCode, Object? cause})
    : super(debugMessage, cause);

  final int? statusCode;
}

/// Missing or expired credentials.
final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.debugMessage = 'Unauthorized']);
}

/// A requested record does not exist.
final class NotFoundException extends AppException {
  const NotFoundException(super.debugMessage);
}

/// Input rejected by a business rule.
final class ValidationException extends AppException {
  const ValidationException(super.debugMessage);
}

/// Reading or writing device storage failed.
final class StorageException extends AppException {
  const StorageException(super.debugMessage, [super.cause]);
}

/// Anything else. Wraps unexpected errors so the UI can still respond.
final class UnexpectedException extends AppException {
  const UnexpectedException(super.debugMessage, [super.cause]);

  /// Wraps [error] unless it already is an [AppException].
  static AppException from(Object error) => error is AppException
      ? error
      : UnexpectedException(error.runtimeType.toString(), error);
}
