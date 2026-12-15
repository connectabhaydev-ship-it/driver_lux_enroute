import 'package:meta/meta.dart';

/// Base for every exception the network layer throws.
/// `toString()` returns the user-facing message, so blocs can show `e.toString()`.
@immutable
class AppExceptions implements Exception {
  const AppExceptions(this.message, [this.prefix = '']);

  final String message;
  final String prefix;

  @override
  String toString() => prefix.isEmpty ? message : '$prefix $message';
}

/// Timeout, connection error or other transport failure.
class FetchDataException extends AppExceptions {
  const FetchDataException([String? message]) : super(message ?? '');
}

/// No connection: the request never reached the server.
class NoConnectionException extends FetchDataException {
  const NoConnectionException([super.message]);
}

/// 400
class BadRequestException extends AppExceptions {
  const BadRequestException([String? message]) : super(message ?? '');
}

/// 401
class UnAuthorizedException extends AppExceptions {
  const UnAuthorizedException([String? message]) : super(message ?? '');
}

/// 403
class ForbiddenException extends AppExceptions {
  const ForbiddenException([String? message]) : super(message ?? '');
}

/// 404
class NotFoundException extends AppExceptions {
  const NotFoundException([String? message]) : super(message ?? '');
}

/// 409
class ConflictException extends AppExceptions {
  const ConflictException([String? message, this.code]) : super(message ?? '');

  /// The body's `code` (e.g. `OFFER_TAKEN`), when it sent one.
  final String? code;
}

/// 413
class RequestEntityTooLargeException extends AppExceptions {
  const RequestEntityTooLargeException([String? message])
    : super(message ?? '');
}

/// 422
class ValidationException extends AppExceptions {
  const ValidationException([String? message]) : super(message ?? '');
}

/// 429
class TooManyRequestsException extends AppExceptions {
  const TooManyRequestsException([String? message]) : super(message ?? '');
}

/// 5xx
class InternalServerErrorException extends AppExceptions {
  const InternalServerErrorException([String? message]) : super(message ?? '');
}

/// Response body could not be parsed.
/// Not named `FormatException` so it does not shadow `dart:core`.
class DataFormatException extends AppExceptions {
  const DataFormatException([String? message]) : super(message ?? '');
}

/// The request was cancelled through its `CancelToken`. Blocs should ignore it.
class RequestCancelledException extends AppExceptions {
  const RequestCancelledException([String? message]) : super(message ?? '');
}
