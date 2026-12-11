/// The only exception type allowed to cross layer boundaries.
///
/// The data layer translates every low-level failure (socket errors,
/// timeouts, bad status codes, malformed JSON, storage failures) into one of
/// these subtypes. Domain and presentation code only ever see an
/// [AppException], and because the hierarchy is `sealed`, a `switch` over it is
/// checked for exhaustiveness by the compiler.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  /// Developer-facing description. Not shown to users directly.
  final String message;

  /// The original error, kept for logging and debugging.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, DNS failure, timeout, or the request was otherwise unable
/// to reach the server.
final class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause});
}

/// The server answered with a non-success status code.
final class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode, super.cause});

  final int? statusCode;
}

/// The server answered, but the payload was not in the expected shape.
final class ParseException extends AppException {
  const ParseException(super.message, {super.cause});
}

/// Reading or writing local persistent storage failed.
final class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}
