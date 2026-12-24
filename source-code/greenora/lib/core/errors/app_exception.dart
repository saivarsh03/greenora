/// Unified application exception hierarchy for data and domain layers.
sealed class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}

final class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});
}

final class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

final class StorageException extends AppException {
  const StorageException(super.message, {super.code});
}

final class UnexpectedException extends AppException {
  const UnexpectedException(super.message, {super.code});
}
