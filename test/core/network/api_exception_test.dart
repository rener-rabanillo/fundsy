import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_error_mapper.dart';
import 'package:fundsy/core/network/api_exception.dart';

void main() {
  test('reads the server error envelope', () {
    final error = ApiException.fromResponse(429, {
      'status': 'error',
      'error': {
        'code': 'TOO_MANY_REQUESTS',
        'message': 'Wait.',
        'details': {'retry_after_seconds': 42},
      },
    });
    expect(error.statusCode, 429);
    expect(error.code, 'TOO_MANY_REQUESTS');
    expect(error.retryAfterSeconds, 42);
    expect(
      ApiErrorMapper.toAppException(error),
      isA<AuthException>()
          .having((e) => e.code, 'code', AppErrorCode.tooManyRequests)
          .having((e) => e.args['seconds'], 'seconds', 42),
    );
  });

  test('a body that is not the envelope is a bad response', () {
    final error = ApiException.fromResponse(502, '<html>Bad gateway</html>');
    expect(error.code, ApiException.badResponse);
    expect(ApiErrorMapper.toAppException(error), isA<ServiceUnavailableException>());
  });

  test('no response is a network error, shown as unavailable', () {
    final error = ApiException.fromDioException(
      DioException(
        requestOptions: RequestOptions(path: '/user'),
        type: DioExceptionType.connectionError,
      ),
    );
    expect(error.isNetworkError, isTrue);
    expect(ApiErrorMapper.toAppException(error), isA<ServiceUnavailableException>());
  });

  test('server codes map to the app codes the screens word', () {
    AppErrorCode? codeOf(String code, int status) =>
        ApiErrorMapper.toAppException(ApiException(code: code, message: code, statusCode: status)).code;
    expect(codeOf('INVALID_CREDENTIALS', 401), AppErrorCode.invalidCredentials);
    expect(codeOf('INCORRECT_PASSWORD', 403), AppErrorCode.incorrectPassword);
    expect(codeOf('EMAIL_TAKEN', 409), AppErrorCode.emailTaken);
    expect(codeOf('INVALID_OTP', 422), AppErrorCode.invalidCode);
    expect(codeOf('WEAK_PASSWORD', 422), AppErrorCode.weakPassword);
    expect(codeOf('INVALID_REFRESH_TOKEN', 401), AppErrorCode.sessionExpired);
    expect(codeOf('INTERNAL_ERROR', 500), AppErrorCode.serverUnavailable);
  });

  test('toString never carries the message (it could hold user data)', () {
    expect(const ApiException(code: 'X', message: 'secret', statusCode: 400).toString(), isNot(contains('secret')));
  });
}
