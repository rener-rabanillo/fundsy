import 'package:dio/dio.dart';

/// A failed call to the Fundsy server: either the server's error envelope
/// (`{ status: 'error', error: { code, message, details } }`) or a transport
/// problem (no response at all).
///
/// Data-layer only: repositories translate it into an `AppException` (see
/// `ApiErrorMapper`), so domain and presentation never see it.
class ApiException implements Exception {
  const ApiException({required this.code, required this.message, this.statusCode, this.details = const {}});

  /// No response: the server couldn't be reached, or the request timed out.
  static const String networkError = 'NETWORK_ERROR';

  /// A response that isn't the server's JSON envelope (e.g. a proxy's HTML page).
  static const String badResponse = 'BAD_RESPONSE';

  /// An authenticated call was made without a session on this device.
  static const String notSignedIn = 'NOT_SIGNED_IN';

  /// The HTTP status, or null when there was no response.
  final int? statusCode;

  /// The server's `UPPER_SNAKE_CASE` code (`INVALID_CREDENTIALS`, `VERSION_CONFLICT`…) or one of the codes above.
  final String code;

  /// English, for developers. Never shown to users.
  final String message;

  /// The envelope's `details` (a conflict's `record`, a rule's `constraint`, `retry_after_seconds`).
  final Map<String, Object?> details;

  /// True when the server wasn't reached (offline, DNS, timeout, refused connection).
  bool get isNetworkError => code == networkError;

  /// A 5xx, or no answer at all: the request may be retried as is.
  bool get isServerUnavailable => isNetworkError || (statusCode != null && statusCode! >= 500);

  int? get retryAfterSeconds => switch (details['retry_after_seconds']) {
    final int seconds => seconds,
    _ => null,
  };

  factory ApiException.fromDioException(DioException error) {
    if (error.error case final ApiException inner) return inner;
    final response = error.response;
    if (response == null) {
      return ApiException(code: networkError, message: error.type.name);
    }
    return ApiException.fromResponse(response.statusCode, response.data);
  }

  /// Reads the error envelope from a response body.
  factory ApiException.fromResponse(int? statusCode, Object? body) {
    if (body case {'error': {'code': final String code} && final Map<String, Object?> error}) {
      return ApiException(
        statusCode: statusCode,
        code: code,
        message: error['message'] as String? ?? code,
        details: switch (error['details']) {
          final Map<String, Object?> details => details,
          _ => const {},
        },
      );
    }
    return ApiException(statusCode: statusCode, code: badResponse, message: 'Unexpected response ($statusCode).');
  }

  /// Only the status and code: never the message's data or the request.
  @override
  String toString() => 'ApiException(${statusCode ?? '-'} $code)';
}
